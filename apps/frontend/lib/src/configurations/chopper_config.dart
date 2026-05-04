import 'package:chopper/chopper.dart';
import 'package:trendo/src/domain/api_clients/ai_stylist_api_client.dart';
import 'package:trendo/src/domain/api_clients/auth_api_client.dart';
import 'package:trendo/src/domain/api_clients/inspiration_api_client.dart';
import 'package:trendo/src/domain/api_clients/non_auth_ai_stylist_api_client.dart';
import 'package:trendo/src/domain/api_clients/profile_api_client.dart';
import 'package:trendo/src/domain/api_clients/profile_preferences_api_client.dart';
import 'package:trendo/src/domain/api_clients/shopping_api_client.dart';
import 'package:trendo/src/domain/api_clients/subscriptions_api_client.dart';
import 'package:trendo/src/domain/api_clients/wardrobe_api_client.dart';
import 'package:trendo/src/helpers/converters/custom_api_json_converter.dart';

/// Backend API base URL.
///
/// Set at build time via:
///   flutter run --dart-define=API_URL=http://localhost:3001
///   flutter build ipa --dart-define=API_URL=https://api.trendo.fashion
///
/// Defaults to production. See `apps/frontend/README.md` for details.
///
/// Issue: #15
const apiBaseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://api.trendo.fashion',
);

final List<ChopperService> _unauthorisedServices = [
  NonAuthAiStylistApiClient.create(),
  AuthApiClient.create(),
];

final List<ChopperService> _authorisedServices = [
  ProfileApiClient.create(),
  ProfilePreferencesApiClient.create(),
  WardrobeApiClient.create(),
  AiStylistApiClient.create(),
  InspirationApiClient.create(),
  ShoppingApiClient.create(),
  SubscriptionsApiClient.create(),
];

ChopperClient initChopperClient({
  List<Interceptor> interceptors = const [],
  bool authorised = true,
  Authenticator? authenticator,
}) {
  return ChopperClient(
    baseUrl: Uri.parse(apiBaseUrl),
    services: authorised ? _authorisedServices : _unauthorisedServices,
    converter: CustomApiJsonConverter(),
    interceptors: interceptors,
    errorConverter: CustomApiJsonConverter(),
    authenticator: authenticator,
  );
}
