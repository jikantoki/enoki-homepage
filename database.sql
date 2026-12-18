-- phpMyAdmin SQL Dump
-- version 5.2.1-1.el7.remi
-- https://www.phpmyadmin.net/
--
-- ホスト: localhost
-- 生成日時: 2026 年 1 月 04 日 09:33
-- サーバのバージョン： 5.7.44-log
-- PHP のバージョン: 7.4.33

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;


-- --------------------------------------------------------

--
-- テーブルの構造 `api_list`
--

CREATE TABLE `api_list` (
  `secretId` varchar(64) NOT NULL COMMENT 'APIの内部処理用ID',
  `apiId` text NOT NULL COMMENT '実際に使われるID',
  `apiToken` text NOT NULL COMMENT '暗号化していないト－クン',
  `apiAccessKey` text NOT NULL COMMENT 'ハッシュ化されたアクセスキー'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='API管理用';

-- --------------------------------------------------------

--
-- テーブルの構造 `api_listForView`
--

CREATE TABLE `api_listForView` (
  `secretId` varchar(64) NOT NULL COMMENT '内部処理用ID',
  `apiName` text NOT NULL COMMENT 'APIの名前',
  `apiAuthor` text COMMENT 'APIの管理者名',
  `apiURL` text COMMENT 'API製作者が誘導に使う用URL'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='api_listの表示に関する部分';

-- --------------------------------------------------------

--
-- テーブルの構造 `follow_list`
--

CREATE TABLE `follow_list` (
  `followId` varchar(64) NOT NULL COMMENT '友達登録関係識別用ランダムID',
  `fromUserId` varchar(64) NOT NULL COMMENT '申請元のランダムユーザーID',
  `toUserId` varchar(64) NOT NULL COMMENT '申請先のランダムユーザーID',
  `unixtime` int(11) NOT NULL COMMENT 'フォローした時間unixtime',
  `status` text NOT NULL COMMENT '承認中or友達登録完了などの情報'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------

--
-- テーブルの構造 `location_list`
--

CREATE TABLE `location_list` (
  `secretId` varchar(64) NOT NULL COMMENT '内部処理用ユーザーID',
  `lat` double NOT NULL COMMENT '緯度',
  `lng` double NOT NULL COMMENT '経度',
  `unixtime` int(11) NOT NULL COMMENT '取得した時間unixtime',
  `ipAddress` text NOT NULL COMMENT '取得元のIPアドレス',
  `batteryLevel` int(11) DEFAULT NULL COMMENT '取得時のバッテリー残量',
  `batteryCharging` tinyint(1) DEFAULT NULL COMMENT '取得時に充電中だったか？'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='位置情報リスト';

-- --------------------------------------------------------

--
-- テーブルの構造 `mail_list`
--

CREATE TABLE `mail_list` (
  `secretId` varchar(64) NOT NULL COMMENT '内部処理用ID',
  `mailAddress` text NOT NULL COMMENT 'メアド',
  `mailAddressStatus` text COMMENT 'メアドの有効確認とか'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='メアドのリスト';

-- --------------------------------------------------------

--
-- テーブルの構造 `push_token_list`
--

CREATE TABLE `push_token_list` (
  `pushId` varchar(64) NOT NULL COMMENT 'プッシュ通知管理用ユニークID',
  `secretId` varchar(64) DEFAULT NULL COMMENT 'ユーザー特定用ID',
  `push_endPoint` text NOT NULL,
  `push_publicKey` text NOT NULL,
  `push_authToken` text NOT NULL,
  `createdAt` int(11) NOT NULL COMMENT '作られた時間のunixtime'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------

--
-- テーブルの構造 `user_accesstoken_list`
--

CREATE TABLE `user_accesstoken_list` (
  `tokenId` varchar(64) NOT NULL COMMENT 'トークン管理用ID',
  `secretId` varchar(64) NOT NULL COMMENT '内部処理用ID',
  `token` text NOT NULL COMMENT 'アクセストークン',
  `createdAt` int(11) NOT NULL COMMENT 'トークン発行時間unixtime',
  `retryCount` int(11) DEFAULT NULL COMMENT 'リトライした回数',
  `lockedAt` int(11) DEFAULT NULL COMMENT 'リトライ失敗につきロックをしたUNIXTIME'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------

--
-- テーブルの構造 `user_list`
--

CREATE TABLE `user_list` (
  `secretId` varchar(64) NOT NULL COMMENT '内部処理用ID',
  `userId` varchar(64) NOT NULL COMMENT '表示用ID',
  `createdAt` int(11) NOT NULL COMMENT '登録時間のunixtime',
  `status` text COMMENT 'ユーザーステータス',
  `role` varchar(32) NOT NULL DEFAULT 'user' COMMENT 'ユーザー権限 (admin / user)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------

--
-- テーブルの構造 `user_mail_list`
--

CREATE TABLE `user_mail_list` (
  `secretId` varchar(64) NOT NULL COMMENT '内部処理用ID',
  `mailAddress` text NOT NULL COMMENT 'メアド',
  `status` text NOT NULL COMMENT 'メアドの有効状態',
  `token` text COMMENT 'ワンタイムトークン'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ユーザーのメールアドレスを保存';

-- --------------------------------------------------------

--
-- ビュー用の代替構造 `USER_MAIL_VIEW`
-- (実際のビューを参照するには下にあります)
--
CREATE TABLE `USER_MAIL_VIEW` (
`secretId` varchar(64)
,`userId` varchar(64)
,`createdAt` int(11)
,`status` text
,`role` varchar(32)
,`mailAddress` text
,`mailStatus` text
,`mailToken` text
);

-- --------------------------------------------------------

--
-- テーブルの構造 `user_profile_list`
--

CREATE TABLE `user_profile_list` (
  `secretId` varchar(64) NOT NULL COMMENT '内部処理用ID',
  `icon` text COMMENT 'アイコンのURL',
  `coverImg` text COMMENT 'カバー画像のURL',
  `name` text COMMENT 'ユーザー名',
  `message` text COMMENT 'ステータスメッセージ'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------

--
-- ビュー用の代替構造 `USER_PROFILE_VIEW`
-- (実際のビューを参照するには下にあります)
--
CREATE TABLE `USER_PROFILE_VIEW` (
`secretId` varchar(64)
,`userId` varchar(64)
,`createdAt` int(11)
,`status` text
,`role` varchar(32)
,`icon` text
,`coverImg` text
,`name` text
,`message` text
);

-- --------------------------------------------------------

--
-- テーブルの構造 `user_secret_list`
--

CREATE TABLE `user_secret_list` (
  `secretId` varchar(64) NOT NULL COMMENT '内部処理用ID',
  `password` text NOT NULL COMMENT 'ハッシュされたパスワード',
  `otp` text COMMENT 'ワンタイムトークン',
  `otpExpiresAt` int(11) DEFAULT NULL COMMENT 'ログインOTPの有効期限unixtime',
  `otpRetryCount` int(11) NOT NULL DEFAULT 0 COMMENT 'ログインOTPの試行回数',
  `resetOtp` text COMMENT 'パスワードリセット用トークン（ハッシュ）',
  `resetOtpExpiresAt` int(11) DEFAULT NULL COMMENT 'リセット用トークンの有効期限unixtime',
  `resetOtpRetryCount` int(11) NOT NULL DEFAULT 0 COMMENT 'リセット用トークンの試行回数'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------

--
-- ビュー用の代替構造 `USER_TOKEN_VIEW`
-- (実際のビューを参照するには下にあります)
--
CREATE TABLE `USER_TOKEN_VIEW` (
`secretId` varchar(64)
,`userId` varchar(64)
,`userCreatedAt` int(11)
,`status` text
,`role` varchar(32)
,`token` text
,`tokenCreatedAt` int(11)
);

-- --------------------------------------------------------

--
-- ビュー用の構造 `USER_MAIL_VIEW`
--
DROP TABLE IF EXISTS `USER_MAIL_VIEW`;

CREATE VIEW `USER_MAIL_VIEW`  AS SELECT `user_list`.`secretId` AS `secretId`, `user_list`.`userId` AS `userId`, `user_list`.`createdAt` AS `createdAt`, `user_list`.`status` AS `status`, `user_list`.`role` AS `role`, `user_mail_list`.`mailAddress` AS `mailAddress`, `user_mail_list`.`status` AS `mailStatus`, `user_mail_list`.`token` AS `mailToken` FROM (`user_mail_list` join `user_list`) WHERE (`user_mail_list`.`secretId` = `user_list`.`secretId`) ;

-- --------------------------------------------------------

--
-- ビュー用の構造 `USER_PROFILE_VIEW`
--
DROP TABLE IF EXISTS `USER_PROFILE_VIEW`;

CREATE VIEW `USER_PROFILE_VIEW`  AS SELECT `user_list`.`secretId` AS `secretId`, `user_list`.`userId` AS `userId`, `user_list`.`createdAt` AS `createdAt`, `user_list`.`status` AS `status`, `user_list`.`role` AS `role`, `user_profile_list`.`icon` AS `icon`, `user_profile_list`.`coverImg` AS `coverImg`, `user_profile_list`.`name` AS `name`, `user_profile_list`.`message` AS `message` FROM (`user_list` join `user_profile_list`) WHERE (`user_list`.`secretId` = `user_profile_list`.`secretId`) ;

-- --------------------------------------------------------

--
-- ビュー用の構造 `USER_TOKEN_VIEW`
--
DROP TABLE IF EXISTS `USER_TOKEN_VIEW`;

CREATE VIEW `USER_TOKEN_VIEW`  AS SELECT `user_list`.`secretId` AS `secretId`, `user_list`.`userId` AS `userId`, `user_list`.`createdAt` AS `userCreatedAt`, `user_list`.`status` AS `status`, `user_list`.`role` AS `role`, `user_accesstoken_list`.`token` AS `token`, `user_accesstoken_list`.`createdAt` AS `tokenCreatedAt` FROM (`user_list` join `user_accesstoken_list`) WHERE (`user_list`.`secretId` = `user_accesstoken_list`.`secretId`) ;

-- --------------------------------------------------------

--
-- テーブルの構造 `app_list`
--

CREATE TABLE `app_list` (
  `appId` varchar(64) NOT NULL COMMENT 'アプリの一意な識別ID (URLスラッグ)',
  `name` varchar(255) NOT NULL COMMENT 'アプリ名',
  `type` varchar(32) NOT NULL DEFAULT 'app' COMMENT '種別 (app / game)',
  `category` varchar(64) DEFAULT NULL COMMENT 'カテゴリ (ゲーム/メディア/ポータルサイト/便利ツール/ソーシャル/Mod・拡張機能/開発/その他)',
  `price` int(11) NOT NULL DEFAULT 0 COMMENT '価格 (0は無料)',
  `icon` mediumtext DEFAULT NULL COMMENT 'アプリアイコンURLまたはBase64',
  `thumbnail` mediumtext DEFAULT NULL COMMENT 'サムネイル画像URLまたはBase64',
  `description` longtext DEFAULT NULL COMMENT '紹介文 (Markdown形式)',
  `summary` text DEFAULT NULL COMMENT '概要・キャッチコピー',
  `platforms` text DEFAULT NULL COMMENT '対応プラットフォーム (JSON配列)',
  `languages` text DEFAULT NULL COMMENT '使用言語 (JSON配列)',
  `links` text DEFAULT NULL COMMENT '外部リンク一覧 (JSON配列: text, icon, url)',
  `githubUrl` text DEFAULT NULL COMMENT 'GitHub リポジトリURL',
  `videoUrl` text DEFAULT NULL COMMENT '紹介動画 YouTube URL',
  `images` mediumtext DEFAULT NULL COMMENT '紹介スクリーンショット画像URL一覧 (JSON配列)',
  `rating` double NOT NULL DEFAULT 5.0 COMMENT '評価レーティング (1.0 - 5.0)',
  `downloads` varchar(32) NOT NULL DEFAULT 'NEW' COMMENT 'ダウンロード数表示用テキスト',
  `developer` varchar(255) DEFAULT 'エノキ電気' COMMENT '開発者・開発元名称',
  `featured` tinyint(1) NOT NULL DEFAULT 0 COMMENT '注目・ピックアップフラグ (1: 注目, 0: 通常)',
  `isUnfinished` tinyint(1) NOT NULL DEFAULT 0 COMMENT '未完成フラグ (1: 未完成, 0: 完成)',
  `tags` text DEFAULT NULL COMMENT 'タグ一覧 (JSON配列)',
  `createdAt` int(11) NOT NULL COMMENT '登録日時 (unixtime秒)',
  `updatedAt` int(11) NOT NULL COMMENT '更新日時 (unixtime秒)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='アプリ・ゲーム情報リスト';

-- --------------------------------------------------------
--
-- テーブルの構造 `rate_limit_list`
--

CREATE TABLE `rate_limit_list` (
  `rateKey` varchar(64) NOT NULL COMMENT 'レート制限キー（sha256）',
  `windowStart` int(11) NOT NULL COMMENT '窓の開始unixtime',
  `count` int(11) NOT NULL DEFAULT 0 COMMENT '窓の中の回数'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='レート制限用カウンタ';

-- --------------------------------------------------------

--
-- テーブルの構造 `music_list`
--

CREATE TABLE `music_list` (
  `musicId` varchar(64) NOT NULL COMMENT '楽曲の一意な識別ID (URLスラッグ)',
  `title` varchar(255) NOT NULL COMMENT '楽曲タイトル',
  `name` varchar(255) DEFAULT NULL COMMENT '楽曲表示名',
  `artist` varchar(255) NOT NULL COMMENT 'アーティスト名',
  `album` varchar(255) DEFAULT NULL COMMENT 'アルバム名',
  `albumType` varchar(32) NOT NULL DEFAULT 'single' COMMENT '作品種別 (single / album / ep)',
  `genre` varchar(64) NOT NULL DEFAULT '歌モノ' COMMENT 'ジャンル (歌モノ / インスト / AI楽曲等)',
  `bpm` int(11) NOT NULL DEFAULT 120 COMMENT 'テンポ (BPM)',
  `price` int(11) NOT NULL DEFAULT 0 COMMENT '価格 (0は無料)',
  `audioUrl` text DEFAULT NULL COMMENT 'サーバー上の音声ファイルURL (mp3 / wav / m4a等)',
  `cover` mediumtext DEFAULT NULL COMMENT 'カバーアート・ジャケット画像URLまたはBase64',
  `icon` mediumtext DEFAULT NULL COMMENT '楽曲アイコンURL',
  `thumbnail` mediumtext DEFAULT NULL COMMENT 'サムネイル画像URL',
  `duration` int(11) NOT NULL DEFAULT 180 COMMENT '楽曲の長さ (秒)',
  `durationFormatted` varchar(16) NOT NULL DEFAULT '3:00' COMMENT '楽曲の長さ (分:秒形式)',
  `releaseDate` bigint(20) NOT NULL COMMENT 'リリース日時 (ミリ秒unixtime)',
  `releaseDateFormatted` varchar(32) DEFAULT NULL COMMENT 'リリース日表示用文字列 (YYYY/MM/DD)',
  `plays` varchar(32) NOT NULL DEFAULT 'NEW' COMMENT '再生回数表示テキスト',
  `rating` double NOT NULL DEFAULT 5.0 COMMENT '評価レーティング (1.0 - 5.0)',
  `featured` tinyint(1) NOT NULL DEFAULT 0 COMMENT '注目・ピックアップ曲フラグ (1: 注目, 0: 通常)',
  `isTrending` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'トレンド曲フラグ (1: トレンド, 0: 通常)',
  `isUnfinished` tinyint(1) NOT NULL DEFAULT 0 COMMENT '未完成フラグ (1: 未完成, 0: 完成)',
  `tags` text DEFAULT NULL COMMENT 'タグ一覧 (JSON配列)',
  `themeColor` varchar(32) NOT NULL DEFAULT '#4F46E5' COMMENT 'テーマカラーHEX',
  `accentColor` varchar(32) NOT NULL DEFAULT '#38BDF8' COMMENT 'アクセントカラーHEX',
  `audioPreset` varchar(32) NOT NULL DEFAULT 'citypop' COMMENT 'シンセプリセット名 (citypop, lofi, synthwave, piano等)',
  `description` text DEFAULT NULL COMMENT '楽曲解説・紹介文',
  `lyrics` longtext DEFAULT NULL COMMENT '歌詞 (LRCタイムタグまたはテキスト)',
  `composer` varchar(255) DEFAULT NULL COMMENT '作曲者名',
  `lyricist` varchar(255) DEFAULT NULL COMMENT '作詞者名',
  `createdAt` int(11) NOT NULL COMMENT '登録日時 (unixtime秒)',
  `updatedAt` int(11) NOT NULL COMMENT '更新日時 (unixtime秒)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='楽曲・音楽情報リスト（音声ファイルURL含む）';

--
-- ダンプしたテーブルのインデックス
--

--
-- テーブルのインデックス `api_list`
--
ALTER TABLE `api_list`
  ADD PRIMARY KEY (`secretId`);

--
-- テーブルのインデックス `api_listForView`
--
ALTER TABLE `api_listForView`
  ADD PRIMARY KEY (`secretId`);

--
-- テーブルのインデックス `follow_list`
--
ALTER TABLE `follow_list`
  ADD PRIMARY KEY (`followId`);

--
-- テーブルのインデックス `location_list`
--
ALTER TABLE `location_list`
  ADD PRIMARY KEY (`secretId`);

--
-- テーブルのインデックス `mail_list`
--
ALTER TABLE `mail_list`
  ADD PRIMARY KEY (`secretId`);

--
-- テーブルのインデックス `push_token_list`
--
ALTER TABLE `push_token_list`
  ADD PRIMARY KEY (`pushId`);

--
-- テーブルのインデックス `user_accesstoken_list`
--
ALTER TABLE `user_accesstoken_list`
  ADD PRIMARY KEY (`tokenId`);

--
-- テーブルのインデックス `user_list`
--
ALTER TABLE `user_list`
  ADD PRIMARY KEY (`secretId`),
  ADD UNIQUE KEY `userId` (`userId`);

--
-- テーブルのインデックス `user_mail_list`
--
ALTER TABLE `user_mail_list`
  ADD PRIMARY KEY (`secretId`);

--
-- テーブルのインデックス `user_profile_list`
--
ALTER TABLE `user_profile_list`
  ADD PRIMARY KEY (`secretId`);

--
-- テーブルのインデックス `user_secret_list`
--
ALTER TABLE `user_secret_list`
  ADD PRIMARY KEY (`secretId`);

--
-- テーブルのインデックス `app_list`
--
ALTER TABLE `app_list`
  ADD PRIMARY KEY (`appId`),
  ADD KEY `type` (`type`),
  ADD KEY `featured` (`featured`),
  ADD KEY `isUnfinished` (`isUnfinished`),
  ADD KEY `createdAt` (`createdAt`);

--
-- テーブルのインデックス `music_list`
--
ALTER TABLE `music_list`
  ADD PRIMARY KEY (`musicId`),
  ADD KEY `genre` (`genre`),
  ADD KEY `featured` (`featured`),
  ADD KEY `isTrending` (`isTrending`),
  ADD KEY `isUnfinished` (`isUnfinished`),
  ADD KEY `createdAt` (`createdAt`);

-- --------------------------------------------------------
--
-- 管理者権限対応のマイグレーション（既存データベース更新用）
--
-- --------------------------------------------------------
-- ALTER TABLE `user_list` ADD COLUMN `role` varchar(32) NOT NULL DEFAULT 'user' COMMENT 'ユーザー権限 (admin / user)';
-- CREATE OR REPLACE VIEW `USER_PROFILE_VIEW` AS SELECT `user_list`.`secretId` AS `secretId`, `user_list`.`userId` AS `userId`, `user_list`.`createdAt` AS `createdAt`, `user_list`.`status` AS `status`, `user_list`.`role` AS `role`, `user_profile_list`.`icon` AS `icon`, `user_profile_list`.`coverImg` AS `coverImg`, `user_profile_list`.`name` AS `name`, `user_profile_list`.`message` AS `message` FROM (`user_list` join `user_profile_list`) WHERE (`user_list`.`secretId` = `user_profile_list`.`secretId`);
-- CREATE OR REPLACE VIEW `USER_TOKEN_VIEW` AS SELECT `user_list`.`secretId` AS `secretId`, `user_list`.`userId` AS `userId`, `user_list`.`createdAt` AS `userCreatedAt`, `user_list`.`status` AS `status`, `user_list`.`role` AS `role`, `user_accesstoken_list`.`token` AS `token`, `user_accesstoken_list`.`createdAt` AS `tokenCreatedAt` FROM (`user_list` join `user_accesstoken_list`) WHERE (`user_list`.`secretId` = `user_accesstoken_list`.`secretId`);
-- CREATE OR REPLACE VIEW `USER_MAIL_VIEW` AS SELECT `user_list`.`secretId` AS `secretId`, `user_list`.`userId` AS `userId`, `user_list`.`createdAt` AS `createdAt`, `user_list`.`status` AS `status`, `user_list`.`role` AS `role`, `user_mail_list`.`mailAddress` AS `mailAddress`, `user_mail_list`.`status` AS `mailStatus`, `user_mail_list`.`token` AS `mailToken` FROM (`user_mail_list` join `user_list`) WHERE (`user_mail_list`.`secretId` = `user_list`.`secretId`);

-- --------------------------------------------------------
--
-- アプリ新カテゴリ対応マイグレーション (migration_app_categories.sql 参照)
--
-- --------------------------------------------------------
-- UPDATE `app_list` SET `category` = 'ゲーム' WHERE `category` IN ('RPG', 'アクション', 'パズル', 'シミュレーション', '音楽ゲーム', 'レース', 'ストラテジー', 'アドベンチャー', 'カジュアル', 'テーブル', 'エンタメ') OR `type` = 'game';
-- UPDATE `app_list` SET `category` = 'メディア' WHERE `category` IN ('写真', '動画再生＆編集', '音楽＆オーディオ', 'マンガ＆書籍', '音楽');
-- UPDATE `app_list` SET `category` = 'ポータルサイト' WHERE `category` IN ('ポータルサイト', 'ポータル', '天気');
-- UPDATE `app_list` SET `category` = '便利ツール' WHERE `category` IN ('ツール', 'ユーティリティ', '仕事効率化', 'ファイナンス', 'ビジネス', '生産性');
-- UPDATE `app_list` SET `category` = 'ソーシャル' WHERE `category` IN ('ソーシャル', '通信');
-- UPDATE `app_list` SET `category` = '開発' WHERE `category` IN ('教育', 'プログラミング', '開発');
-- UPDATE `app_list` SET `category` = 'Mod・拡張機能' WHERE `category` IN ('Mod', '拡張機能', 'Mod・拡張機能');
-- UPDATE `app_list` SET `category` = 'その他' WHERE `category` IN ('ライフスタイル', '健康＆フィットネス', 'アート＆デザイン') OR `category` IS NULL OR `category` NOT IN ('ゲーム', 'メディア', 'ポータルサイト', '便利ツール', 'ソーシャル', 'Mod・拡張機能', '開発', 'その他');

ALTER TABLE `rate_limit_list`
  ADD PRIMARY KEY (`rateKey`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

-- ===== コイン・ログボ・招待コード（2026-12-18 追加） =====
-- コイン・ログボ・招待コード共通ベース（2026-12-18）
-- 新しいPHPが本番で動く前に実行すること。既存テーブルは壊さない（追加のみ）。
ALTER TABLE `user_list` ADD COLUMN `inviteCode` varchar(8) NULL COMMENT '自分の招待コード（8文字。全アカウント発行）';
ALTER TABLE `user_list` ADD UNIQUE KEY `uq_user_invite_code` (`inviteCode`);

CREATE TABLE IF NOT EXISTS `coin_wallet` (
  `secretId` varchar(64) NOT NULL COMMENT '内部処理用ID',
  `balance` bigint NOT NULL DEFAULT 0 COMMENT 'コイン残高',
  `updatedAt` int(11) NOT NULL COMMENT '更新unixtime',
  PRIMARY KEY (`secretId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='コイン残高';

CREATE TABLE IF NOT EXISTS `coin_ledger` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `secretId` varchar(64) NOT NULL COMMENT '内部処理用ID',
  `delta` bigint NOT NULL COMMENT '増減（付与は正、消費は負）',
  `balanceAfter` bigint NOT NULL COMMENT '増減後の残高',
  `reason` varchar(64) NOT NULL COMMENT 'login_bonus / invite:invitee / invite:inviter 等',
  `idempotencyKey` varchar(191) NULL COMMENT '二重付与防止キー',
  `createdAt` int(11) NOT NULL COMMENT 'unixtime',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_coin_ledger_idem` (`idempotencyKey`),
  KEY `idx_coin_ledger_user` (`secretId`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='コイン取引履歴';

CREATE TABLE IF NOT EXISTS `login_bonus_claims` (
  `secretId` varchar(64) NOT NULL COMMENT '内部処理用ID',
  `bonusDate` date NOT NULL COMMENT '日本時間の日付',
  `bonusCoins` int(11) NOT NULL COMMENT '付与コイン数',
  `claimedAt` int(11) NOT NULL COMMENT '受け取りunixtime',
  PRIMARY KEY (`secretId`, `bonusDate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ログインボーナス受け取り記録';

CREATE TABLE IF NOT EXISTS `invite_redemptions` (
  `inviteeSecretId` varchar(64) NOT NULL COMMENT '招待コードを使った側',
  `inviterSecretId` varchar(64) NOT NULL COMMENT '招待コードの所有者',
  `inviteCode` varchar(8) NOT NULL COMMENT '使われた招待コード',
  `redeemedAt` int(11) NOT NULL COMMENT '使用unixtime',
  `inviteeBonusCoins` int(11) NOT NULL DEFAULT 0 COMMENT '新規側の即時特典',
  `inviterBonusCoins` int(11) NOT NULL DEFAULT 0 COMMENT '招待した側の特典（条件達成時）',
  `inviterBonusPaidAt` int(11) NULL COMMENT '招待した側へ払った時刻（未払いはNULL）',
  PRIMARY KEY (`inviteeSecretId`),
  KEY `idx_invite_inviter` (`inviterSecretId`, `redeemedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='招待コード使用記録';
