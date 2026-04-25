import 'package:chopper/chopper.dart';
import 'package:trendo/src/domain/models/dtos/api_dto.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';

part 'inspiration_api_client.chopper.dart';

@ChopperApi()
abstract class InspirationApiClient extends ChopperService {
  @POST(path: '/inspiration/recommendation', optionalBody: true)
  Future<Response<ApiResponseDto>> getInspirations({
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/inspiration/recommendation-input')
  Future<Response<ApiResponseDto>> searchInspirations(
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/inspiration')
  Future<Response<ApiResponseDto>> saveInspiration(
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/inspiration')
  Future<Response<ApiResponseDto>> getSavedInspirations({
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @DELETE(path: '/inspiration/{id}')
  Future<Response<ApiResponseDto>> deleteInspiration(
    @Path('id') int itemId, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/outfit-check/recommendation/')
  Future<Response<ApiResponseDto>> inspirationCheck(
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  static InspirationApiClient create([ChopperClient? client]) => _$InspirationApiClient(client);
}
