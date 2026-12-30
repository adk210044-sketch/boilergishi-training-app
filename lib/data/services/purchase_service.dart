import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// 買い切りプラン (非消耗型) 課金の商品ID。¥980。
/// App Store Connect / Google Play Console 側で、この文字列と一致する
/// 「アプリ内購入商品(Non-Consumable / 買い切り)」を作成しておくこと。
/// (旧ID 'unlock_all_exams' はアカウント内の別アプリと重複したため、
///  App Store Connect 上では 'boiler_unlock_all_exams' として作成し直した)
const String kUnlockAllProductId = 'boiler_unlock_all_exams';

/// 月額サブスクリプション課金の商品ID。¥480/月。
/// Google Play Console / App Store Connect 側で、この文字列と一致する
/// 自動更新サブスクリプション商品を作成しておくこと。
/// (旧ID 'unlock_all_exams_monthly' は一度ドル表記の不具合のため削除し、
///  App Store Connect 上では 'boiler_unlock_all_exams_monthly' として
///  作成し直した)
const String kMonthlySubscriptionProductId =
    'boiler_unlock_all_exams_monthly';

/// 購入プランの種別。
enum PurchasePlan { oneTime, subscription }

/// 購入結果を呼び出し元に伝えるためのステータス。
enum PurchaseResult { success, pending, error, cancelled }

/// in_app_purchase パッケージのラッパー。
/// - 商品情報の取得 (買い切り・サブスクリプションの2商品)
/// - 購入フローの開始
/// - 購入の復元 (restore)
/// - 購入完了イベントの監視
///
/// Web platform では in_app_purchase が対応していないため、
/// 全メソッドは no-op / 失敗として振る舞う (kIsWeb ガード)。
class PurchaseService {
  PurchaseService._();
  static final PurchaseService instance = PurchaseService._();

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  bool _initialized = false;
  bool _storeAvailable = false;
  ProductDetails? _oneTimeProduct;
  ProductDetails? _subscriptionProduct;

  /// 買い切り購入が確定した時に呼ばれるコールバック。
  /// main.dart / AppState から登録し、DBの purchased フラグを立てる。
  void Function()? onPurchaseSuccess;

  /// サブスクリプション購入(新規 or 更新)が確定した時に呼ばれるコールバック。
  void Function()? onSubscriptionActive;

  /// サブスクリプションが失効/キャンセルされた時に呼ばれるコールバック。
  void Function()? onSubscriptionInactive;

  /// エラー発生時に呼ばれるコールバック (UIへのSnackBar表示等に利用)。
  void Function(String message)? onPurchaseError;

  bool get storeAvailable => _storeAvailable;

  /// 後方互換用: 買い切り商品の ProductDetails。
  ProductDetails? get product => _oneTimeProduct;
  ProductDetails? get oneTimeProduct => _oneTimeProduct;
  ProductDetails? get subscriptionProduct => _subscriptionProduct;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    if (kIsWeb) {
      // Web platform は in_app_purchase 非対応。常に無効。
      _storeAvailable = false;
      return;
    }

    _storeAvailable = await _iap.isAvailable();
    if (!_storeAvailable) return;

    // 購入イベントの監視を開始 (アプリ起動中は常時リスニング)
    _subscription = _iap.purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (Object error) {
        onPurchaseError?.call('購入処理中にエラーが発生しました: $error');
      },
    );

    await _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final response = await _iap.queryProductDetails({
        kUnlockAllProductId,
        kMonthlySubscriptionProductId,
      });
      if (response.error != null) {
        if (kDebugMode) {
          debugPrint('IAP queryProductDetails error: ${response.error}');
        }
      }
      for (final p in response.productDetails) {
        if (p.id == kUnlockAllProductId) {
          _oneTimeProduct = p;
        } else if (p.id == kMonthlySubscriptionProductId) {
          _subscriptionProduct = p;
        }
      }
      if (response.notFoundIDs.isNotEmpty && kDebugMode) {
        debugPrint('IAP product not found on store: ${response.notFoundIDs}');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('IAP _loadProducts exception: $e');
    }
  }

  /// 購入を開始する。[plan] で買い切り/サブスクリプションを選択する。
  /// ストア側のUIが起動し、結果は purchaseStream 経由で非同期に通知される
  /// (このメソッド自体は起動できたかのみを返す)。
  Future<bool> buy({PurchasePlan plan = PurchasePlan.oneTime}) async {
    if (kIsWeb || !_storeAvailable) {
      onPurchaseError?.call('この環境では購入機能を利用できません。');
      return false;
    }
    var target = plan == PurchasePlan.oneTime
        ? _oneTimeProduct
        : _subscriptionProduct;
    if (target == null) {
      // 商品情報が未取得なら再取得を試みる
      await _loadProducts();
      target = plan == PurchasePlan.oneTime
          ? _oneTimeProduct
          : _subscriptionProduct;
    }
    if (target == null) {
      onPurchaseError?.call('商品情報を取得できませんでした。通信環境をご確認ください。');
      return false;
    }
    final purchaseParam = PurchaseParam(productDetails: target);
    try {
      if (plan == PurchasePlan.subscription) {
        return await _iap.buyNonConsumable(purchaseParam: purchaseParam);
      }
      return await _iap.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      onPurchaseError?.call('購入を開始できませんでした: $e');
      return false;
    }
  }

  /// 過去の購入を復元する (機種変更・再インストール時等)。
  /// 買い切り・サブスクリプションいずれの購入もこの1回の呼び出しで復元される
  /// (purchaseStream 経由で両方の PurchaseDetails が流れてくる)。
  Future<void> restore() async {
    if (kIsWeb || !_storeAvailable) {
      onPurchaseError?.call('この環境では復元機能を利用できません。');
      return;
    }
    try {
      await _iap.restorePurchases();
    } catch (e) {
      onPurchaseError?.call('復元に失敗しました: $e');
    }
  }

  void _handlePurchaseUpdates(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      final isSubscription =
          purchase.productID == kMonthlySubscriptionProductId;
      switch (purchase.status) {
        case PurchaseStatus.pending:
          // 支払い承認待ち等。UIでローディング表示する場合はここで通知可能。
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (isSubscription) {
            onSubscriptionActive?.call();
          } else {
            onPurchaseSuccess?.call();
          }
          if (purchase.pendingCompletePurchase) {
            _iap.completePurchase(purchase);
          }
          break;
        case PurchaseStatus.error:
          onPurchaseError?.call(purchase.error?.message ?? '購入処理でエラーが発生しました。');
          if (purchase.pendingCompletePurchase) {
            _iap.completePurchase(purchase);
          }
          break;
        case PurchaseStatus.canceled:
          if (isSubscription) {
            onSubscriptionInactive?.call();
          }
          if (purchase.pendingCompletePurchase) {
            _iap.completePurchase(purchase);
          }
          break;
      }
    }
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    _initialized = false;
  }
}
