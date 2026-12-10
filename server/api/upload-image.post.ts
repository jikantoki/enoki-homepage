import { promises as fs } from 'fs'
import path from 'path'
import { defineEventHandler, createError, readMultipartFormData, getRequestHeader } from 'h3'

const ALLOWED_EXTENSIONS = ['.png', '.jpg', '.jpeg', '.webp', '.svg', '.gif']
const MAX_FILE_SIZE = 15 * 1024 * 1024 // 15MB

export default defineEventHandler(async (event) => {
  try {
    const formData = await readMultipartFormData(event)

    if (!formData || formData.length === 0) {
      throw createError({
        statusCode: 400,
        statusMessage: '画像ファイルが見つかりません。',
      })
    }

    const filePart =
      formData.find((part) => part.name === 'image' || part.name === 'file') ||
      formData.find((part) => part.filename)

    if (!filePart || !filePart.filename || !filePart.data) {
      throw createError({
        statusCode: 400,
        statusMessage: '有効な画像データが含まれていません。',
      })
    }

    if (filePart.data.length > MAX_FILE_SIZE) {
      throw createError({
        statusCode: 400,
        statusMessage: '画像サイズが上限（15MB）を超えています。',
      })
    }

    const rawExt = path.extname(filePart.filename).toLowerCase()
    const ext = rawExt || '.png'

    if (!ALLOWED_EXTENSIONS.includes(ext)) {
      throw createError({
        statusCode: 400,
        statusMessage: `非対応の画像形式です。許可されている形式: ${ALLOWED_EXTENSIONS.join(', ')}`,
      })
    }

    const subDirPart = formData.find((part) => part.name === 'subDir')
    const subDir = subDirPart && subDirPart.data ? subDirPart.data.toString().trim() : 'images'
    const safeSubDir = (subDir === 'apps' || subDir === 'music') ? subDir : 'images'

    const config = useRuntimeConfig()
    const apiHost = String(config.public?.apiHost || '').replace(/\/+$/, '')

    // 1. PHP API サーバーが設定されている場合は PHP サーバーへ転送して保存
    //    ※ ここでローカル保存にフォールバックすると、APIサーバー上に存在しないURLが返り
    //      本番で画像が 404 になるため、PHP の結果（エラー含む）をそのまま返す
    if (apiHost) {
      const phpFormData = new FormData()
      const blob = new Blob([filePart.data], { type: filePart.type || 'image/png' })
      phpFormData.append('image', blob, filePart.filename)
      phpFormData.append('subDir', safeSubDir)

      // 管理者判定に必要なログイン情報 (id / token) も PHP へ引き継ぐ
      const headers: Record<string, string> = {
        apiid: String(config.public?.apiId || ''),
        apitoken: String(config.public?.apiToken || ''),
        apipassword: String(config.public?.apiAccesskey || ''),
      }
      const userId = getRequestHeader(event, 'id')
      const userToken = getRequestHeader(event, 'token')
      if (userId) headers.id = userId
      if (userToken) headers.token = userToken

      const phpRes = await fetch(`${apiHost}/uploadImage.php`, {
        method: 'POST',
        headers,
        body: phpFormData,
      })
      const text = await phpRes.text()
      let phpJson: any = null
      try {
        phpJson = JSON.parse(text)
      } catch {
        // JSON 以外（Apache のエラーページ等）
      }
      if (phpRes.ok && phpJson && phpJson.status === 'ok') {
        return phpJson
      }
      throw createError({
        statusCode: phpRes.ok ? 502 : phpRes.status,
        statusMessage:
          phpJson?.reason || `APIサーバーへの画像アップロードに失敗しました (HTTP ${phpRes.status})`,
      })
    }

    // 2. APIサーバー未設定（完全ローカル開発）の場合のみ、ローカルの php/public/uploads/images に保存
    const subPath = safeSubDir === 'images' ? '' : `/${safeSubDir}`
    const uploadDir = path.resolve(process.cwd(), `php/public/uploads/images${subPath}`)
    await fs.mkdir(uploadDir, { recursive: true })

    const timestamp = Date.now()
    const randomHex = Math.random().toString(36).substring(2, 10)
    const finalFilename = `img_${timestamp}_${randomHex}${ext}`
    const targetFilePath = path.join(uploadDir, finalFilename)

    await fs.writeFile(targetFilePath, filePart.data)

    // APIホスト未設定時は相対パスを返す（存在しない本番ホストのURLを返さない）
    const publicUrl = `/public/uploads/images${subPath}/${finalFilename}`

    return {
      status: 'ok',
      url: publicUrl,
      filename: finalFilename,
      originalName: filePart.filename,
      size: filePart.data.length,
    }
  } catch (error: any) {
    console.error('Image upload error:', error)
    throw createError({
      statusCode: error.statusCode || 500,
      statusMessage: error.statusMessage || error.message || '画像のアップロード中にエラーが発生しました。',
    })
  }
})
