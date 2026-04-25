import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:trendo/src/bloc/subscriptions/subscriptions_state.dart';
import 'package:trendo/src/constants/external_links.dart';
import 'package:trendo/src/constants/general_constants.dart';
import 'package:trendo/src/domain/api_clients/subscriptions_api_client.dart';
import 'package:trendo/src/domain/interfaces/reset_state_interface.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';
import 'package:trendo/src/domain/services/in_app_purchase_service.dart';
import 'package:trendo/src/domain/services/logger_service.dart';
import 'package:trendo/src/domain/services/url_launcher_service.dart';
import 'package:trendo/src/enums/api_client_tag_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/transformers/debounce_transformer.dart';

final class SubscriptionsCubit extends Cubit<SubscriptionsState> implements ResetStateInterface {
  SubscriptionsCubit({
    required InAppPurchaseService inAppPurchaseService,
    required SubscriptionsApiClient subscriptionsApiClient,
  })  : _inAppPurchaseService = inAppPurchaseService,
        _subscriptionsApiClient = subscriptionsApiClient,
        super(const SubscriptionsState());

  final InAppPurchaseService _inAppPurchaseService;
  final SubscriptionsApiClient _subscriptionsApiClient;
  final LoggerService _logger = LoggerService(name: 'Subscription Cubit');
  StreamSubscription<List<PurchaseDetails>>? _purchaseStreamSubscription;

  @override
  void resetState({bool clearStorage = true}) {
    emit(SubscriptionsState());
  }

  Future<void> startSubscriptionListening() async {
    await _inAppPurchaseService.initialize();
    if (_inAppPurchaseService.isAvailable) {
      if (_purchaseStreamSubscription != null) {
        _purchaseStreamSubscription!.cancel();
      }
      Stream<List<PurchaseDetails>> iapStream = _inAppPurchaseService.purchaseStream.transform(DebounceTransformer(Duration(seconds: 1)));
      _purchaseStreamSubscription = iapStream.listen(
        (purchases) => _handlePurchase(purchases),
        onDone: () {
          _purchaseStreamSubscription = null;
        },
        onError: (error) {
          _logger.logError(method: 'startSubscriptionListening', message: error.toString());
          _purchaseStreamSubscription = null;
          emit(state.copyWith(subscriptionPurchasingStatus: GeneralStatus.error));
        },
      );
    } else {
      emit(state.copyWith(subscriptionPurchasingStatus: GeneralStatus.error));
    }
  }

  @override
  Future<void> close() {
    _purchaseStreamSubscription?.cancel();
    _purchaseStreamSubscription = null;
    return super.close();
  }

  Future<void> purchaseSubscription() async {
    try {
      await _inAppPurchaseService.purchaseProduct();

      // test purchase flow until the app is released
      emit(state.copyWith(subscriptionPurchasingStatus: GeneralStatus.loading));
      final startDate = DateTime.now();
      final endDate = startDate.add(const Duration(days: 30));
      final Map<String, dynamic> payload = {
        'type': GeneralConstants.subscriptionId,
        'startDate': startDate.millisecondsSinceEpoch,
        'endDate': endDate.millisecondsSinceEpoch,
        'description': '',
      };
      await _subscriptionsApiClient.setSubscription(payload, tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual, tokenType: ApiClientTokenType.parent));
      emit(state.copyWith(subscriptionPurchasingStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'purchaseSubscription', message: error.toString());
      emit(state.copyWith(subscriptionPurchasingStatus: GeneralStatus.error));
    }
  }

  Future<void> cancelSubscription() async {
    final url = Platform.isIOS ? ExternalLinks.appStoreSubscriptions : ExternalLinks.googlePlaySubscriptions;
    await UrlLauncherService.openUrlInExternalApp(url);
  }

  void setReason(int? reason) {
    emit(state.copyWith(reason: reason));
  }

  Future<void> _handlePurchase(List<PurchaseDetails> purchaseDetailsList) async {
    emit(state.copyWith(subscriptionPurchasingStatus: GeneralStatus.loading));
    for (final purchaseDetails in purchaseDetailsList) {
      switch (purchaseDetails.status) {
        case PurchaseStatus.pending:
          continue;
        case PurchaseStatus.error:
        case PurchaseStatus.canceled:
          emit(state.copyWith(subscriptionPurchasingStatus: GeneralStatus.error));
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (purchaseDetails.productID == GeneralConstants.subscriptionId) {
            await verifySubscription(purchaseDetails.verificationData.serverVerificationData);
          } else {
            emit(state.copyWith(subscriptionPurchasingStatus: GeneralStatus.error));
          }
          break;
      }
      if (purchaseDetails.pendingCompletePurchase) {
        await _inAppPurchaseService.completePurchase(purchaseDetails);
      }
    }
  }

  Future<void> verifySubscription(String token) async {
    try {
      final tokenMap = {'token': token};
      final result = Platform.isIOS
          ? await _subscriptionsApiClient.validateAppleSubscription(tokenMap,
              tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual, tokenType: ApiClientTokenType.parent))
          : await _subscriptionsApiClient.validateGoogleSubscription(tokenMap,
              tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual, tokenType: ApiClientTokenType.parent));
      if (result.body != null) {
        emit(state.copyWith(subscriptionPurchasingStatus: GeneralStatus.success));
      } else {
        emit(state.copyWith(subscriptionPurchasingStatus: GeneralStatus.error));
      }
    } catch (error) {
      _logger.logError(method: 'verifySubscription', message: error.toString());
      emit(state.copyWith(subscriptionPurchasingStatus: GeneralStatus.error));
    }
  }
}
