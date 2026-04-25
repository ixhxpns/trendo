import 'package:chopper/chopper.dart';
import 'package:trendo/src/domain/models/dtos/api_dto.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';

part 'subscriptions_api_client.chopper.dart';

@ChopperApi()
abstract class SubscriptionsApiClient extends ChopperService {
  @POST(path: '/subscription')
  Future<Response<ApiResponseDto>> setSubscription(
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/subscription/{id}')
  Future<Response<ApiResponseDto>> updateSubscription(
    @Path('id') int id,
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/subscription/apple-check')
  Future<Response<ApiResponseDto>> validateAppleSubscription(
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/subscription/google-check')
  Future<Response<ApiResponseDto>> validateGoogleSubscription(
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  // Test request, not for production
  @GET(path: '/shopping/products/{type}')
  Future<Response<ApiResponseDto>> getSubscription(
    @Path('type') String type, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  static SubscriptionsApiClient create([ChopperClient? client]) => _$SubscriptionsApiClient(client);
}
