import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// 内购服务
///
/// TODO: 配置 Google Play / App Store 内购商品
/// 参考 iOS 版 RevenueCatManager.swift
class InAppPurchaseService {
  static final InAppPurchase _iap = InAppPurchase.instance;
  static bool _isAvailable = false;

  /// 初始化
  static Future<void> init() async {
    _isAvailable = await _iap.isAvailable();
    if (!_isAvailable) {
      debugPrint('⚠️ 内购不可用');
      return;
    }
    // TODO: 监听购买流
    // _iap.purchaseStream.listen(_onPurchaseUpdated);
  }

  /// 是否可用
  static bool get isAvailable => _isAvailable;

  /// 查询产品
  static Future<List<ProductDetails>> getProducts(
      Set<String> productIds) async {
    final response = await _iap.queryProductDetails(productIds);
    return response.productDetails;
  }

  /// 购买
  static Future<void> purchase(ProductDetails product) async {
    final purchaseParam = PurchaseParam(productDetails: product);
    await _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  /// 恢复购买
  static Future<void> restorePurchases() async {
    await _iap.restorePurchases();
  }
}
