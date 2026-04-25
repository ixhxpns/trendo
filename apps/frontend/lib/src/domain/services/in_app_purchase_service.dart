import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';

final class InAppPurchaseService {
  InAppPurchaseService();

  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  bool _available = false;

  bool get isAvailable {
    return _available;
  }

  Stream<List<PurchaseDetails>> get purchaseStream {
    return _inAppPurchase.purchaseStream;
  }

  Future<void> initialize() async {
    _available = await _inAppPurchase.isAvailable();
  }

  Future<void> restorePurchases() async {
    if (_available) {
      await _inAppPurchase.restorePurchases();
    }
  }

  Future<void> purchaseProduct() async {
    // if (_available) {
    //   const Set<String> ids = <String>{GeneralConstants.subscriptionId};
    //   final ProductDetailsResponse response = await InAppPurchase.instance.queryProductDetails(ids);
    //   if (response.notFoundIDs.isEmpty) {
    //     final PurchaseParam purchaseParam = PurchaseParam(productDetails: response.productDetails[0]);
    //     await InAppPurchase.instance.buyNonConsumable(purchaseParam: purchaseParam);
    //     return;
    //   }
    // }
    // throw Exception('Purchase failed');

    // test purchase flow until the app is released
    return;
  }

  Future<void> completePurchase(PurchaseDetails purchaseDetails) async {
    await _inAppPurchase.completePurchase(purchaseDetails);
  }
}
