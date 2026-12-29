import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// AdMob バナー広告の広告ユニットID。
///
/// 本番用の広告ユニットID (AdMobコンソールで作成済み) を使用します。
/// デバッグビルド時は誤クリック・無効ポリシー違反防止のため
/// Google公式の「テスト広告ユニットID」にフォールバックします。
class AdUnitIds {
  // 本アプリ(ボイラー技士合格トレーニング)はiOSのみ配信するため、
  // iOS用のAdMobアプリ・広告ユニットを新規作成済み(AdMobアプリID:
  // ca-app-pub-1683177610891884~9369053978)。
  // Androidは配信しないため、Android用IDは旧アプリ(衛生管理者試験 1日9問)の
  // ものを暫定的に残しているだけで、実際に使用されることはない。
  // Android バナー広告 本番ユニットID (未使用・配信対象外)
  static const String androidBannerProd =
      'ca-app-pub-1683177610891884/7399837193';

  // iOS バナー広告 本番ユニットID (本アプリ専用・設定済み)
  static const String iosBannerProd = 'ca-app-pub-1683177610891884/6327957663';

  // Android バナー広告 テストユニットID (Google公式、デバッグ時のみ使用)
  static const String androidBannerTest =
      'ca-app-pub-3940256099942544/6300978111';

  // iOS バナー広告 テストユニットID (Google公式、デバッグ時のみ使用)
  static const String iosBannerTest = 'ca-app-pub-3940256099942544/2934735716';

  // Android インタースティシャル広告 本番ユニットID (未使用・配信対象外)
  static const String androidInterstitialProd =
      'ca-app-pub-1683177610891884/1650346056';

  // iOS インタースティシャル広告 本番ユニットID (本アプリ専用・設定済み)
  static const String iosInterstitialProd =
      'ca-app-pub-1683177610891884/1650346056';

  // Android インタースティシャル広告 テストユニットID (Google公式、デバッグ時のみ使用)
  static const String androidInterstitialTest =
      'ca-app-pub-3940256099942544/1033173712';

  // iOS インタースティシャル広告 テストユニットID (Google公式、デバッグ時のみ使用)
  static const String iosInterstitialTest =
      'ca-app-pub-3940256099942544/4411468910';

  static String get banner {
    // dart:io の Platform は Web ビルドでコンパイルエラーになるため、
    // Web/Android/iOS を判定できる defaultTargetPlatform (foundation.dart) を使用する。
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    // デバッグビルドではテストIDを使用し、リリースビルドでのみ本番IDを使用する。
    if (kReleaseMode) {
      return isIOS ? iosBannerProd : androidBannerProd;
    }
    return isIOS ? iosBannerTest : androidBannerTest;
  }

  static String get interstitial {
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    if (kReleaseMode) {
      return isIOS ? iosInterstitialProd : androidInterstitialProd;
    }
    return isIOS ? iosInterstitialTest : androidInterstitialTest;
  }
}

/// google_mobile_ads のラッパー。
///
/// - 無料版ユーザーにのみ広告を表示する (有料版購入者・7日間トライアル中には一切表示しない)
/// - Web platform では google_mobile_ads が対応していないため no-op
/// - バナー広告は画面下部に控えめに表示する
/// - インタースティシャル広告(全画面広告)は、1日分の問題(8問)を解き終えて
///   結果画面に遷移する節目のみに表示し、画面遷移のたびに毎回出すようなことはしない
class AdService {
  AdService._();
  static final AdService instance = AdService._();

  bool _initialized = false;
  InterstitialAd? _interstitialAd;
  bool _interstitialLoading = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    if (kIsWeb) return; // Web platform は非対応
    try {
      await MobileAds.instance.initialize();
    } catch (e) {
      if (kDebugMode) debugPrint('AdService.init failed: $e');
    }
  }

  /// バナー広告をロードする。呼び出し側で dispose() を管理すること。
  /// Web platform や広告初期化前は null を返す。
  BannerAd? createBannerAd({
    required AdSize size,
    required void Function(Ad ad) onLoaded,
    void Function(Ad ad, LoadAdError error)? onFailed,
  }) {
    if (kIsWeb) return null;
    return BannerAd(
      adUnitId: AdUnitIds.banner,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onLoaded,
        onAdFailedToLoad: (ad, error) {
          if (kDebugMode) debugPrint('Banner ad failed to load: $error');
          ad.dispose();
          onFailed?.call(ad, error);
        },
      ),
    )..load();
  }

  /// インタースティシャル広告を事前にロードしておく。
  /// 次に [showInterstitialAd] を呼んだ際、ロード済みならすぐに表示できる。
  void preloadInterstitialAd() {
    if (kIsWeb || _interstitialLoading || _interstitialAd != null) return;
    _interstitialLoading = true;
    InterstitialAd.load(
      adUnitId: AdUnitIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialLoading = false;
        },
        onAdFailedToLoad: (error) {
          if (kDebugMode) {
            debugPrint('Interstitial ad failed to load: $error');
          }
          _interstitialAd = null;
          _interstitialLoading = false;
        },
      ),
    );
  }

  /// ロード済みのインタースティシャル広告を表示する。
  /// ロードが間に合っていない場合は何も表示しない (完走フローを妨げない)。
  /// 表示後は自動的に次回分のプリロードを行う。
  void showInterstitialAd({void Function()? onDismissed}) {
    final ad = _interstitialAd;
    if (kIsWeb || ad == null) {
      onDismissed?.call();
      return;
    }
    _interstitialAd = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        onDismissed?.call();
        preloadInterstitialAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        if (kDebugMode) {
          debugPrint('Interstitial ad failed to show: $error');
        }
        ad.dispose();
        onDismissed?.call();
        preloadInterstitialAd();
      },
    );
    ad.show();
  }
}
