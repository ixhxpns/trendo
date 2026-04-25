import 'package:location/location.dart';

final class GeolocationService {
  GeolocationService();

  final Location _location = Location();

  Future<LocationData> getCurrentGeolocation() async {
    final bool serviceEnabled = await _location.serviceEnabled();
    if (serviceEnabled) {
      PermissionStatus permission = await _location.hasPermission();
      if (permission == PermissionStatus.granted || permission == PermissionStatus.grantedLimited) {
        await _location.changeSettings(accuracy: LocationAccuracy.low);
        return await _location.getLocation();
      } else if (permission == PermissionStatus.deniedForever) {
        throw Exception('Location permission is denied, we cannot get your location.');
      } else {
        permission = await _location.requestPermission();
        return await getCurrentGeolocation();
      }
    } else {
      await _location.requestService();
      return await getCurrentGeolocation();
    }
  }
}
