# このプロジェクトの絶対ルール

## 🚨 最重要ルール: Codemagicでビルド・提出する前に必ずビルド番号を上げる

**背景**: これまで何度も「App Store Connectにビルドがいつまでも表示されない」という
問題が発生しているが、原因は毎回同じ — `pubspec.yaml` の `version:` 行の
ビルド番号(`+`以降の数字)を上げないまま、既にアップロード済みの番号で
再度アップロードしようとしていたため。Appleは同一バージョン+ビルド番号の
重複アップロードをサイレントに拒否する(エラーメッセージが分かりにくい)。

**このルールを破ると毎回同じ事故が起きる。例外は一切ない。**

### 必須の作業手順(Codemagicでビルド/提出を行う全てのケースで実施)

1. **Codemagicでのビルド実行を伝える/依頼する前に、必ず最初に以下を実行する:**
   ```bash
   cd /home/user/flutter_app && grep "^version:" pubspec.yaml
   ```
2. **現在の `version: X.Y.Z+N` の `N` (ビルド番号) を必ず `N+1` に上げる。**
   - コード変更の有無に関係なく、**Codemagicで新規ビルドを走らせるたびに必ず上げる**
   - 「前回失敗したはずだから同じ番号で良い」という判断は禁止
     (Codemagicのビルド自体は成功していても、App Store Connect側で
     「処理中」のまま止まっている可能性があるため、同じ番号は常に危険)
   - `Z`(パッチ)や `Y`(マイナー)は正式リリースのタイミング以外は変更しない。
     上げるのは常に `+N` のビルド番号のみ。
3. ビルド番号を上げたら、**必ず** 以下を実行してコミット・プッシュする:
   ```bash
   cd /home/user/flutter_app && git add pubspec.yaml && git commit -m "ビルド番号をX.Y.Z+Nに更新" && git push github main
   ```
4. その後で初めて、ユーザーにCodemagicでのビルド実行を依頼する。

### チェックリスト(Codemagic関連の作業依頼・報告のたびに自己確認する)

- [ ] ユーザーが「ビルドして」「提出して」「TestFlightに上げて」
      「ビルドが出てこない」などCodemagic関連の話をしたら、
      **真っ先に** `pubspec.yaml` のバージョン行を確認したか?
- [ ] 前回Codemagicでビルドを実行済みの番号と、今から実行しようとしている
      番号が **重複していないか** を確認したか?
- [ ] ビルド番号を上げてコミット・プッシュ**してから**ユーザーに
      ビルド実行を依頼しているか?(上げ忘れたまま「ビルドしてください」
      と言っていないか)

## プロジェクト基本情報

- iOS専用リリース。Android完全除外(`android/`は
  `/home/user/archived_android_platform/android_backup_20261229/` に退避済み)
- Bundle ID: `com.boilergishi.training`
- Codemagicアプリ: `boilergishi-training-app`、ワークフロー: `ios-workflow`
  (表示名 "Boilergishi Training iOS Workflow")
- GitHubリポジトリ: `https://github.com/adk210044-sketch/boilergishi-training-app`
- App Store Connect: App名「ボイラー技士試験_1日8問」、Apple ID `6853602573`、
  SKU `boilergishi-training-ios-001`
- テーマカラー: ダークネイビー(#1C3A6B系)。緑は一切使用しない。
- 無料セッション: トライアル外は直近1回分のみ無料
