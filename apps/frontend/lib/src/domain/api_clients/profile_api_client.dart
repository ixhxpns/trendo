import 'package:chopper/chopper.dart';
import 'package:trendo/src/domain/models/dtos/api_dto.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';
import 'package:trendo/src/enums/api_client_tag_enum.dart';
import 'package:http/http.dart' show MultipartFile;

part 'profile_api_client.chopper.dart';

@ChopperApi()
abstract class ProfileApiClient extends ChopperService {
  @GET(path: '/profile/me')
  Future<Response<ApiResponseDto>> get({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @POST(path: '/profile/update', headers: {'Content-Type': 'multipart/form-data'})
  @multipart
  Future<Response<ApiResponseDto>> update(
    @PartMap() List<PartValue> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @DELETE(path: '/profile/me')
  Future<Response<ApiResponseDto>> delete({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @POST(path: '/profile/change-password')
  Future<Response<ApiResponseDto>> changePassword(
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/weather/forecast')
  Future<Response<ApiResponseDto>> getWeatherForecast(
    @QueryMap() Map<String, dynamic> params, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/calendar')
  Future<Response<ApiResponseDto>> getCalendarOutfits(
    @Query('dateFilter') int date, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/calendar')
  Future<Response<ApiResponseDto>> addOutfitToCalendar(
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @DELETE(path: '/calendar/{id}')
  Future<Response<ApiResponseDto>> deleteOutfitFromCalendar(
    @Path('id') int id, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/statistics/all')
  Future<Response<ApiResponseDto>> getAllStatistics({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @GET(path: '/child')
  Future<Response<ApiResponseDto>> getAllChildren({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @POST(path: '/child')
  Future<Response<ApiResponseDto>> createChild(
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/child/{id}')
  Future<Response<ApiResponseDto>> updateChild(
    @Path('id') int id,
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: 'child/{id}/login', optionalBody: true)
  Future<Response<ApiResponseDto>> signInAsChild(
    @Path('id') int id, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual, tokenType: ApiClientTokenType.parent),
  });

  @POST(path: '/profile/common-upload-image', headers: {'Content-Type': 'multipart/form-data'})
  @multipart
  Future<Response<ApiResponseDto>> uploadImageToServer(
    @PartFile() MultipartFile? image, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  static ProfileApiClient create([ChopperClient? client]) => _$ProfileApiClient(client);
}
