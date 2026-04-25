import 'package:app_tracking_transparency/app_tracking_transparency.dart';

final class AdMobService {
  const AdMobService();

  Future<void> requestTrackingPermission() async {
    if (await AppTrackingTransparency.trackingAuthorizationStatus == TrackingStatus.notDetermined) {
      await AppTrackingTransparency.requestTrackingAuthorization();
    }
  }
}