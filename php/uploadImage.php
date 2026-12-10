<?php
require_once '../env.php';
require_once './settings.php';
require_once DIR_ROOT . '/php/myAutoLoad.php';
require_once DIR_ROOT . '/php/functions/authAPIforUse.php';
require_once DIR_ROOT . '/php/functions/authAccountforUse.php';
require_once DIR_ROOT . '/php/functions/imageStorage.php';

header('Content-Type: application/json; charset=UTF-8');

// ==================== 管理者権限チェック ====================
// $secretId は authAccountforUse.php で設定される
if (!isUserAdmin($secretId)) {
  echo json_encode([
    'status' => 'forbidden',
    'reason' => '管理者アカウントのみ画像をアップロードできます。',
    'errCode' => 403,
  ], JSON_UNESCAPED_UNICODE);
  exit;
}

$subDir = isset($_REQUEST['subDir']) ? trim($_REQUEST['subDir'], '/\\') : 'images';
// 安全なサブディレクトリのみ許可
if ($subDir !== 'apps' && $subDir !== 'music' && $subDir !== 'images') {
  $subDir = 'images';
}

$allowed_exts = ['png', 'jpg', 'jpeg', 'webp', 'svg', 'gif'];
$targetDirs = getUploadTargetDirectories($subDir === 'images' ? '' : $subDir);

if (empty($targetDirs)) {
  // 権限不足が原因であることが多いため、保存先パスと PHP の実行ユーザーを返して原因を特定しやすくする
  $primaryDir = dirname(__FILE__) . '/public/uploads/images' . ($subDir === 'images' ? '' : '/' . $subDir);
  $runUser = function_exists('posix_geteuid') && function_exists('posix_getpwuid')
    ? (posix_getpwuid(posix_geteuid())['name'] ?? 'unknown')
    : get_current_user();
  error_log("uploadImage: upload dir not writable: {$primaryDir} (php user: {$runUser})");
  echo json_encode([
    'status' => 'error',
    'reason' => "サーバーの保存先フォルダに書き込めません: {$primaryDir}（PHP実行ユーザー: {$runUser}）。フォルダの権限を確認してください。",
  ], JSON_UNESCAPED_UNICODE);
  exit;
}

// 0. post_max_size を超えた場合は $_FILES / $_POST が空になるため、先に検出して理由を返す
$contentLength = isset($_SERVER['CONTENT_LENGTH']) ? intval($_SERVER['CONTENT_LENGTH']) : 0;
if ($contentLength > 0 && empty($_FILES) && empty($_POST) && stripos($_SERVER['CONTENT_TYPE'] ?? '', 'multipart/form-data') !== false) {
  echo json_encode([
    'status' => 'error',
    'reason' => '送信データがサーバーの上限 (post_max_size=' . ini_get('post_max_size') . ') を超えています。画像サイズを小さくしてください。',
  ], JSON_UNESCAPED_UNICODE);
  exit;
}

// 1. 通常の multipart/form-data によるファイルアップロードの場合
if (isset($_FILES['image']) || isset($_FILES['file'])) {
  $file = isset($_FILES['image']) ? $_FILES['image'] : $_FILES['file'];

  if ($file['error'] !== UPLOAD_ERR_OK) {
    echo json_encode([
      'status' => 'error',
      'reason' => uploadErrorMessage((int)$file['error']),
    ], JSON_UNESCAPED_UNICODE);
    exit;
  }

  $orig_name = (string)$file['name'];

  $fileData = file_get_contents($file['tmp_name']);
  if ($fileData === false) {
    echo json_encode([
      'status' => 'error',
      'reason' => '一時ファイルの読み込みに失敗しました。',
    ], JSON_UNESCAPED_UNICODE);
    exit;
  }

  // ファイル名ではなく中身から形式を判定（拡張子なし・大文字・偽装に対応）
  $ext = detectImageExtension($fileData, $orig_name);
  if ($ext === null || !in_array($ext, $allowed_exts, true)) {
    echo json_encode([
      'status' => 'error',
      'reason' => '対応していない画像形式です。対応形式: PNG, JPEG, WebP, GIF, SVG（HEIC等はPNG/JPEGに変換してください）',
    ], JSON_UNESCAPED_UNICODE);
    exit;
  }

  $timestamp = time();
  $random = bin2hex(random_bytes(4));
  $file_name = "img_{$timestamp}_{$random}.{$ext}";

  $saved = false;
  foreach ($targetDirs as $dir) {
    $dest = rtrim($dir, '/\\') . '/' . $file_name;
    if (@file_put_contents($dest, $fileData) !== false) {
      @chmod($dest, 0644);
      $saved = true;
      break;
    }
  }

  if ($saved) {
    $urlPath = $subDir === 'images' ? "/public/uploads/images/{$file_name}" : "/public/uploads/images/{$subDir}/{$file_name}";
    $fullUrl = toApiPublicAssetUrl($urlPath);
    echo json_encode([
      'status' => 'ok',
      'url' => $fullUrl,
      'path' => $urlPath,
      'filename' => $file_name,
      'originalName' => $orig_name,
      'size' => strlen($fileData),
    ], JSON_UNESCAPED_UNICODE);
    exit;
  } else {
    echo json_encode([
      'status' => 'error',
      'reason' => 'ファイルの保存に失敗しました（保存先フォルダの書き込み権限を確認してください）。',
    ], JSON_UNESCAPED_UNICODE);
    exit;
  }
}

// 2. Base64データによる送信の場合（JSONまたはPOST）
$input_json = file_get_contents('php://input');
$body_data = json_decode($input_json, true) ?: $_POST;

if (isset($body_data['imageBase64']) || isset($body_data['image'])) {
  $dataUri = $body_data['imageBase64'] ?? $body_data['image'];
  $preferredName = !empty($body_data['name']) ? $body_data['name'] : null;
  $url = saveImageUriToFile($dataUri, $subDir === 'images' ? '' : $subDir, $preferredName);

  if ($url && !str_starts_with($url, 'data:')) {
    $parsedPath = parse_url($url, PHP_URL_PATH) ?: $url;
    echo json_encode([
      'status' => 'ok',
      'url' => $url,
      'path' => $parsedPath,
      'filename' => basename($parsedPath),
    ], JSON_UNESCAPED_UNICODE);
    exit;
  } else {
    echo json_encode([
      'status' => 'error',
      'reason' => 'Base64画像の保存に失敗しました。',
    ], JSON_UNESCAPED_UNICODE);
    exit;
  }
}

echo json_encode([
  'status' => 'error',
  'reason' => '画像ファイルまたはBase64データが送信されていません。',
], JSON_UNESCAPED_UNICODE);
