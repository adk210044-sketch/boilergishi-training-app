# App Store 審査メモ (App Review Information)

このファイルには2種類のメモを収録しています。

1. **アプリ本体の審査メモ** — 「配信」→ バージョン情報 →
   「App Review Information」の **メモ (Notes)** 欄に貼り付ける
2. **月額プラン(サブスクリプション)単体の審査メモ** — 「アプリ内課金」→
   「月額プラン」→「審査に関する情報」の **審査メモ (オプション)** 欄に貼り付ける
   (このページは課金アイテムを「審査用に追加」する際に表示される画面)

---

## 2. 月額プラン(サブスクリプション)単体の審査メモ

「月額プラン」の「審査に関する情報」セクションにある
**審査メモ (オプション)** 欄には、以下をそのまま貼り付けてください。
(スクリーンショット欄は、購入画面(Paywall)のスクリーンショットを
アップロードしてください。)

### 日本語

```
【商品概要】
製品ID: boiler_unlock_all_exams_monthly
価格: ¥480 / 月(自動更新サブスクリプション、期間1か月)

この商品を購入すると、国家資格「ボイラー技士」試験対策アプリ
「ボイラー技士合格トレーニング」の以下の機能が、サブスクリプション
継続中は無制限に利用できるようになります。
・全14回分の過去問(1級6回・2級10回)への無制限アクセス
・模試試験モード(本番同様の制限時間・全問構成での演習)
・合格可能性診断(科目別正答率に基づく合否予測)
・苦手復習の無制限利用
・「おかわり」機能(過去のDayを選んで解き直し)
・広告の非表示

【レビュー方法について】
本アプリはログイン・アカウント登録が不要で、インストール後すぐに
全画面をご確認いただけます。また、新規インストールから7日間は
購入せずに同等の全機能を試用できるトライアル期間を設けているため、
レビュー担当者様は課金せずにこのサブスクリプションが解放する機能を
事前にご確認いただくことも可能です。
購入自体をテストされる場合は、ホーム画面下部の「設定」タブ→
「購入プラン」から本サブスクリプションの購入ボタンをご利用ください。
Sandboxテスターアカウントでの購入テストに対応しています。

※本商品とは別に、同じ内容を永続的に解放する買い切りプラン
(製品ID: boiler_unlock_all_exams, ¥980)も提供しています。
ユーザーは購入画面でいずれか一方を選択して購入できます。
```

### English

```
[Product Overview]
Product ID: boiler_unlock_all_exams_monthly
Price: ¥480/month (auto-renewable subscription, 1-month period)

Purchasing this subscription unlocks the following features of
"Boiler Engineer Exam Training" (ボイラー技士合格トレーニング), a study
app for Japan's national "Boiler Engineer" licensing exam, for as long
as the subscription remains active:
- Unlimited access to all 14 past exam sets (6 for Grade 1, 10 for
  Grade 2)
- Mock Exam mode (full-length, timed practice exam matching the real
  test)
- Pass-rate diagnosis (predicted pass/fail based on per-subject
  accuracy)
- Unlimited "weak points" review mode
- "Replay" feature (redo any previously completed daily set)
- Ad removal

[How to Review]
The app does not require any login or account creation, so every
screen is accessible immediately after install. In addition, a 7-day
free trial unlocks the same set of features without any purchase, so
reviewers can evaluate everything this subscription unlocks before
making a purchase.
To test the purchase flow itself, go to the Home screen's bottom
"Settings" tab -> "Purchase plan" and select this monthly
subscription. It can be tested with a Sandbox tester account.

Note: a one-time, non-consumable purchase that unlocks the exact same
features permanently (Product ID: boiler_unlock_all_exams, ¥980) is
also offered as an alternative. Users choose either option on the
purchase screen.
```

---

## 1. アプリ本体の審査メモ

以下の内容を、App Store Connect の
「配信」→ バージョン情報 →「App Review Information」の
**メモ (Notes)** 欄にコピーして使用してください。

---

## 日本語版(社内確認用 / 参考)

### アプリ概要
「ボイラー技士合格トレーニング」は、国家資格「ボイラー技士」(1級・2級)試験の
過去問学習を支援する学習アプリです。ユーザーアカウント作成・ログインは不要で、
インストール後すぐに学習を開始できます(サーバー側の会員情報は保持していません)。

### アプリ内課金(IAP)について
本アプリには以下2種類の課金アイテムがあります。いずれもレビュー時に
**ログイン不要**でアクセスできます(ホーム画面 → 「設定」または
各種ロックされた機能のタップで購入導線が表示されます)。

1. **買い切りプラン**(非消耗型 / Non-Consumable)
   - 製品ID: `boiler_unlock_all_exams`
   - 価格: ¥980(一括購入、永続的に全機能が解放)
2. **月額プラン**(自動更新サブスクリプション)
   - 製品ID: `boiler_unlock_all_exams_monthly`
   - 価格: ¥480 / 月
   - サブスクリプション期間: 1か月

どちらのプランも、購入すると以下が解放されます:
- 全14回分の過去問(1級6回・2級10回)への無制限アクセス
- 模試試験モード(本番同様の制限時間・全問構成での演習)
- 合格可能性診断(科目別正答率に基づく合否予測)
- 苦手復習の無制限利用
- 「おかわり」機能(過去のDayを選んで解き直し)
- 広告の非表示

さらに、**新規インストール後7日間は上記プランを購入しなくても全機能が
無料で試用できるトライアル期間**を設けています(初回起動時刻から7日間)。
レビュー担当者様が課金せずに全機能を確認したい場合は、インストール直後の
状態(トライアル期間中)でそのままご確認いただけます。

### 無料版の制限について
トライアル期間終了後、無料ユーザーは下記の制限があります:
- 過去問は直近1回分のみ解答可能(残り13回はロック表示、タップで
  購入画面へ誘導)
- 模試試験モード・合格可能性診断は有料限定(ロックアイコン付きで表示)
- 苦手復習は1日あたりの出題数に上限あり
- 画面下部にバナー広告を表示(Google AdMob)

### 広告 (AdMob) について
- 使用SDK: Google Mobile Ads (AdMob)
- 表示形式: バナー広告(画面下部)、模試採点時のインタースティシャル広告
- 広告は無料ユーザーにのみ表示されます。購入済み・トライアル中の
  ユーザーには広告は一切表示されません。
- iOS App Tracking Transparency (ATT): 本アプリは広告の
  パーソナライズ目的でのIDFAトラッキングを行っていません
  (該当する場合はATTダイアログの実装状況をご確認の上、必要に応じて
  本メモを更新してください)。

### 試験に関する免責事項
本アプリは国家試験「ボイラー技士」試験の学習支援を目的とした
民間企業提供のアプリであり、試験実施団体(公益財団法人 安全衛生技術
試験協会)・所管官庁(厚生労働省)等の政府機関とは一切関係がありません。
この点はアプリ内「設定」→「本アプリについて」画面に明記しています。

### レビュー用テストアカウントについて
本アプリはユーザーアカウント登録・ログイン機能を持たないため、
テスト用のユーザー名・パスワードは不要です。

### 課金のテスト方法(レビュー担当者様へ)
1. アプリを起動(初回起動から7日間はトライアルとして全機能が利用可能です)
2. トライアル終了後の挙動を確認する場合は、ホーム画面下部の
   「設定」タブ →「購入プラン」から購入導線をご確認いただけます
3. 「買い切りプラン」「月額プラン」いずれもStoreKitの購入ダイアログが
   起動し、Sandboxアカウントでの購入テストが可能です

---

## English version (for App Store Connect "App Review Information" Notes field)

### App Overview
"Boiler Engineer Exam Training" (ボイラー技士合格トレーニング) is a study app
that helps users prepare for Japan's national "Boiler Engineer" licensing
exam (Grade 1 and Grade 2) using past exam questions. The app does not
require account creation or sign-in — users can start studying immediately
after installation. No user account data is stored on any server.

### In-App Purchases
The app offers two IAP products, both accessible without any login
(available from the Home screen's lock icons or the Settings tab):

1. **One-time unlock plan** (Non-Consumable)
   - Product ID: `boiler_unlock_all_exams`
   - Price: ¥980 (one-time purchase, permanently unlocks all features)
2. **Monthly subscription plan** (Auto-Renewable Subscription)
   - Product ID: `boiler_unlock_all_exams_monthly`
   - Price: ¥480/month
   - Subscription period: 1 month

Both plans unlock:
- Unlimited access to all 14 past exam sets (6 for Grade 1, 10 for Grade 2)
- Mock Exam mode (full-length, timed practice exam matching the real test)
- Pass-rate diagnosis (predicted pass/fail based on per-subject accuracy)
- Unlimited "weak points" review mode
- "Replay" feature (redo any previously completed daily set)
- Ad removal

In addition, **every new install includes a 7-day free trial** during
which all premium features are unlocked without any purchase, starting
from the first app launch. Reviewers can fully evaluate all premium
features during this trial period without making a purchase.

### Free Tier Limitations (after trial expires)
- Only the most recent exam set is accessible; the remaining 13 sets are
  shown locked and tap-through to the purchase screen
- Mock Exam mode and Pass-rate diagnosis are premium-only (shown with a
  lock icon)
- Daily limit on the "weak points" review questions
- A banner ad is shown at the bottom of the screen (Google AdMob)

### Advertising (AdMob)
- SDK used: Google Mobile Ads (AdMob)
- Ad formats: banner ad (bottom of screen), interstitial ad shown when
  grading a mock exam
- Ads are shown only to free-tier users. Users who purchased or are
  within the 7-day trial never see any ads.
- The app does not use IDFA for ad personalization/tracking.

### Exam Disclaimer
This app is an independently developed study aid for Japan's national
"Boiler Engineer" licensing exam, provided by a private company. It is
not affiliated with, endorsed by, or representing any government agency
or the official exam body (Japan Industrial Safety and Health
Association) or the Ministry of Health, Labour and Welfare. This
disclaimer is clearly stated in-app under Settings → "About this app".

### Test Account
No login/account system exists in this app, so no test username or
password is required.

### How to Test Purchases
1. Launch the app (all premium features are unlocked for the first
   7 days via the trial, with no purchase needed)
2. To test the post-trial locked state and purchase flow, go to the
   Home screen's bottom "Settings" tab → "Purchase plan"
3. Both the one-time plan and the monthly plan trigger the native
   StoreKit purchase dialog and can be tested with a Sandbox tester
   account
