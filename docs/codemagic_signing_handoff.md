# 指示書: Codemagic「No matching profiles found」エラーの対応

## 背景・状況

新しいFlutterアプリ「boiler-kakomon-master-app」(Bundle ID:
`com.boilerkamokumaster.boilerkakomonmaster`) をCodemagicで初めてビルドしたところ、
以下のエラーで失敗する。

```
No matching profiles found for bundle identifier
"com.boilerkamokumaster.boilerkakomonmaster" and distribution type "app_store"
```

これは、姉妹アプリ「ボイラー技士合格トレーニング」(Bundle ID:
`com.boilergishi.training`) を初めてCodemagicでビルドした際にも**全く同じ理由**で
発生した既知の問題であり、その時の対応方法がそのまま使える。

## 根本原因

このBundle ID専用の「**配布用(App Store)プロビジョニングプロファイル**」が、
Apple Developer Portal / Codemagic上に**まだ一つも存在しない**ため。

- `xcode-project use-profiles` というコマンドは、**既存の**プロファイルを
  取得してXcodeプロジェクトに適用するだけのコマンドであり、
  プロファイル自体が存在しない場合は何も解決してくれない。
- 証明書(Distribution Certificate)はApple Developerアカウント単位で
  **使い回しが可能**(1つのアカウント内の別アプリのものを流用できる)だが、
  **プロビジョニングプロファイルはBundle IDごとに個別**に必要であり、
  新しいBundle IDを使う新規アプリでは必ず最初に1回、プロファイルの
  新規作成が必要になる。

## 「ボイラー技士合格トレーニング」で最終的に解決した方法

以下の順で試行し、③で最終的に解決した。

### ① 失敗: `xcode-project use-profiles` のみ
既存プロファイルを前提とするコマンドのため、プロファイル自体が
存在しない新規Bundle IDでは失敗する。

### ② 失敗(競合): CLIでの自動生成を試みる
```yaml
scripts:
  - name: Set up keychain
    script: keychain initialize
  - name: Fetch signing files
    script: |
      app-store-connect fetch-signing-files "$BUNDLE_ID" \
        --platform IOS \
        --type IOS_APP_STORE \
        --create
  - name: Set up signing certificate
    script: keychain add-certificates
```
`--create` オプションで無ければ新規作成されるはずだったが、
`codemagic.yaml` の `environment.ios_signing` ブロック(Codemagic標準の
自動署名設定)と二重に署名処理が走ってしまい競合した。

### ③ 成功: Apple Developer Portal側で先にプロファイルを作成し、
`codemagic.yaml` で明示的に名前指定する

1. Apple Developer Portal (https://developer.apple.com/account/resources/profiles/list)
   にログイン
2. 「Identifiers」で該当Bundle IDのApp IDが登録済みか確認(無ければ先に作成)
3. 「Profiles」→「+」→ **App Store** 用の配布用プロビジョニングプロファイルを
   新規作成し、該当App IDと既存の配布用証明書(Distribution Certificate)を
   紐付けて発行する
4. Codemagicの「Team settings」→「Code signing identities」で、
   作成したプロファイルと証明書がCodemagic側に認識されていることを確認
   (Apple Developer連携/App Store Connect APIキーが設定済みなら自動同期される)
5. `codemagic.yaml` の `environment.ios_signing` に、作成した
   プロビジョニングプロファイル名と、既存の(使い回す)証明書名を
   **明示的に**指定する:

```yaml
workflows:
  ios-workflow:
    environment:
      ios_signing:
        provisioning_profiles:
          - <新しく作ったプロファイル名>
        certificates:
          - <既存の配布用証明書名>   # 他アプリのものを使い回してOK
```

6. `scripts` 側は `xcode-project use-profiles` のみに戻す
   (CLIでの `fetch-signing-files --create` は使わない。
   `ios_signing` ブロックと競合するため)

参考: 「ボイラー技士合格トレーニング」の実際の `codemagic.yaml` 抜粋
```yaml
workflows:
  ios-workflow:
    name: Boilergishi Training iOS Workflow
    max_build_duration: 60
    instance_type: mac_mini_m2
    integrations:
      app_store_connect: Codemagic-Admin-Key
    environment:
      ios_signing:
        provisioning_profiles:
          - boilergishi_training_appstore_profile
        certificates:
          - anki_gym_distribution_cert   # 別アプリの証明書を流用
      vars:
        APP_STORE_APPLE_ID: 6853602573
        BUNDLE_ID: "com.boilergishi.training"
      flutter: 3.35.4
      xcode: latest
      cocoapods: default
    scripts:
      - name: Set up code signing settings on Xcode project
        script: |
          xcode-project use-profiles
      - name: Get Flutter packages
        script: |
          flutter packages pub get
      - name: Install pods
        script: |
          find . -name "Podfile" -execdir pod install \;
      - name: Flutter build ipa
        script: |
          flutter build ipa --release \
            --build-name=1.0.0 \
            --export-options-plist=/Users/builder/export_options.plist
    artifacts:
      - build/ios/ipa/*.ipa
      - /tmp/xcodebuild_logs/*.log
      - flutter_drive.log
    publishing:
      app_store_connect:
        auth: integration
        submit_to_testflight: true
        submit_to_app_store: false
```

## 新アプリ「boiler-kakomon-master-app」への具体的な対応手順

1. **Apple Developer Portalで新規プロファイル作成**
   - Bundle ID `com.boilerkamokumaster.boilerkakomonmaster` のApp IDが
     登録済みか確認(無ければまず作成)
   - 「Profiles」→「+」→ **App Store** 配布用プロファイルを新規作成
   - 証明書は既存のもの(例: 上記の `anki_gym_distribution_cert` や、
     他アプリで使っている配布用証明書)を選んで紐付けてよい
     (1つのApple Developerアカウント内なら使い回し可能)
   - 発行されたプロファイルに分かりやすい名前を付ける
     (例: `boiler_kakomon_master_appstore_profile`)

2. **Codemagic側の確認**
   - 当該アプリのプロジェクト設定画面の歯車アイコン(⚙️)を開き、
     「Code signing」セクションでApple Developer / App Store Connect
     との連携(APIキー統合)が有効になっているか確認
   - 有効であれば、作成したプロファイルが自動的にCodemagic側にも
     一覧表示されるはず

3. **`codemagic.yaml` の作成/編集**
   - UIベースのワークフローのみで運用している場合は、まず
     「ボイラー技士」と同様に `codemagic.yaml` を使うYAMLベースの
     ワークフローに切り替えるか、もしくはUI上の「iOS code signing」
     設定画面で以下を設定する:
     - Code signing: Automatic ではなく、プロファイル・証明書を
       明示指定できる設定があればそちらを使う
   - YAMLで管理する場合は、上記③の例を参考に
     `environment.ios_signing.provisioning_profiles` /
     `certificates` にそれぞれの名前を指定する

4. **ビルドスクリプトは `xcode-project use-profiles` のみにする**
   (CLIでの `fetch-signing-files --create` は使わず、
   プロファイルは事前にApple Developer Portal側で作成済みの状態にする)

5. **再度「Start new build」を実行**
   - 同じ「No matching profiles found」エラーが出る場合は、
     - Bundle IDのスペルミス(App ID側と `codemagic.yaml` 側で
       完全一致しているか)
     - プロファイルの `distribution type` が `App Store` になっているか
       (Ad Hoc / Development ではないか)
     - CodemagicとApple Developerの連携(APIキー)が正しいチームに
       紐付いているか
     を順に確認する。

## まとめ

| 項目 | 内容 |
|---|---|
| エラー原因 | 新しいBundle ID用の配布用プロビジョニングプロファイルが未作成 |
| 証明書 | 他アプリと共有・使い回し可能 |
| プロファイル | Bundle IDごとに個別作成が必須 |
| 解決した設定方法 | Apple Developer Portalで先にプロファイルを作成 →
`codemagic.yaml` の `ios_signing` で明示的にプロファイル名・証明書名を指定 |
| 避けるべき方法 | `ios_signing` ブロックと `fetch-signing-files --create`
CLIコマンドの併用(競合する) |
