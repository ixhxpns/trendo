import 'package:toastification/toastification.dart';
import 'package:trendo/src/domain/models/exceptions/custom_http_exception.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/navigation/router_config.dart';
import 'package:trendo/src/navigation/router_links.dart';

final class PremiumAccessService {
  const PremiumAccessService._();

  static const Set<String> _premiumBlockingCodes = {
    'SUBSCRIPTION_REQUIRED',
    'FREE_TIER_LIMIT_REACHED',
  };

  static bool isPremiumAccessError(Object error) {
    return error is CustomHttpException && error.code != null && _premiumBlockingCodes.contains(error.code);
  }

  static void handleIfNeeded(Object error) {
    if (!isPremiumAccessError(error)) {
      return;
    }

    final exception = error as CustomHttpException;
    OverlayService.dismissToastNotifications();
    OverlayService.showToastNotification(
      message: exception.details,
      type: ToastificationType.error,
    );
    AppRouterConfig.goRouter.goNamed(AppRouterLinks.subscriptions.name);
  }
}
