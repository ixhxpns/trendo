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
    // baseUrl: Uri.parse('http://fashion-app-backend-new-alb-1281574771.us-east-1.elb.amazonaws.com'), // prod
    // baseUrl: Uri.parse('http://193.56.151.252'), // supplier dev
    baseUrl: Uri.parse('http://localhost:3001'), // local dev (Trendo monorepo backend on :3001)
    services: authorised ? _authorisedServices : _unauthorisedServices,
    converter: CustomApiJsonConverter(),
    interceptors: interceptors,
    errorConverter: CustomApiJsonConverter(),
    authenticator: authenticator,
  );
}
