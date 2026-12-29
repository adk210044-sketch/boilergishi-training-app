# 開発方針メモ(重要・毎回確認すること)

## 配信プラットフォームについて(確認済み・再質問禁止)

**このアプリは iOS のみに配信する。Android版は作らない。**
- `android/` ディレクトリはプロジェクトから削除済み(ビルド対象外)。
  バックアップは `/home/user/archived_android_platform/android_backup_YYYYMMDD/` に保管してあるが、
  復元の指示がない限り触らない。
- Web platform (`web/`) はストア配信物ではなく、開発中の動作確認用プレビューとして引き続き使用する
  (`flutter build web` / プレビューサーバーでの確認は継続する)。
- AdMobもiOS用アプリ・広告ユニットのみを新規作成して使う。Android用IDの差し替えは不要。

## iOS対応について(確認済み・再質問禁止)

このプロジェクトは **iOS向けにも配信する**。過去に「このサンドボックスはiOSの実機ビルドができないため…」という
趣旨の確認を繰り返したが、これは不要なやり取りだった。正しい方針は以下の通り。

### サンドボックス内で完結する作業(これは毎回、確認なしで実施する)
- `ios/` ディレクトリ内の設定ファイルの編集・更新
  - `ios/Runner/Info.plist`(表示名、AdMob App ID、権限説明文など)
  - `ios/Runner.xcodeproj/project.pbxproj`(`PRODUCT_BUNDLE_IDENTIFIER` を Android の
    `applicationId` と必ず一致させる。現在値: `com.boilergishi.training`)
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/`(アプリアイコン一式の差し替え。
    Pythonの `PIL(Pillow)` で元画像から各サイズを生成すればよい。iOSアイコンは
    アルファチャンネル不可のため、不透明背景に変換してから保存すること)
  - `ios/Runner/Base.lproj/LaunchScreen.storyboard` 等の確認
- これらは Dart/Flutter コードと同様、**このLinuxサンドボックスで直接編集・コミットしてよい**。
  IPA生成やコード署名を伴わない設定ファイルの更新は、macOS/Xcodeが無くても問題なく行える。

### サンドボックスではできない作業(ここだけ案内すればよい、毎回聞き返さない)
- `flutter build ios` の実機/IPAビルド実行(macOS + Xcode必須)
- コード署名、Provisioning Profile発行
- App Store Connect へのアプリ登録・提出・TestFlight配信

### 対応ルール
ユーザーから「iOSに出したい」「iOS設定を直して」等の指示があった場合、
**上記「サンドボックス内で完結する作業」はその場で直接実施し、完了報告する**。
「このサンドボックスではiOSビルドができません」という前置きの質問・確認は行わない。
必要であれば完了報告の最後に、mac環境側で必要な残作業(ビルド・署名・ストア提出)を
簡潔に一言添える程度に留める。

## プロジェクト基本情報
- App Name: ボイラー技士合格トレーニング
- Package/Bundle ID (Android/iOS共通): com.boilergishi.training
- 元テンプレート: 衛生管理者試験アプリ(MIGRATION_GUIDE.md参照)
- 問題データ: assets/data/exam_questions.json (640問: 1級240問 + 2級400問)
- 1日の学習問題数: 8問固定 (lv1/lv2共通)
- 無料枠: 直近1回分の過去問 (kFreeExamCount=1)
- 課金: 買い切り¥680 / サブスク¥380(月額) の2プラン
- テーマカラー: 濃紺 (#1C3A6B系、アプリアイコンに合わせたもの。緑系は使用しない)
