import 'package:chopper/chopper.dart';
import 'package:trendo/src/domain/models/dtos/api_dto.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';

part 'profile_preferences_api_client.chopper.dart';

@ChopperApi()
abstract class ProfilePreferencesApiClient extends ChopperService {
  @GET(path: '/color/color-types')
  Future<Response<ApiResponseDto>> getColorTypes({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @GET(path: '/color')
  Future<Response<ApiResponseDto>> getColors({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @POST(path: '/color', optionalBody: true)
  Future<Response<ApiResponseDto>> updateProfileColors(
    @Query('ids') String ids, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/pattern')
  Future<Response<ApiResponseDto>> getPatterns({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @POST(path: '/pattern', optionalBody: true)
  Future<Response<ApiResponseDto>> updateProfilePatterns(
    @Query('ids') String ids, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/style')
  Future<Response<ApiResponseDto>> getClothingStyles({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @POST(path: '/style', optionalBody: true)
  Future<Response<ApiResponseDto>> updateProfileClothingStyles(
    @Query('ids') String ids, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/aesthetic')
  Future<Response<ApiResponseDto>> getAesthetics({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @POST(path: '/aesthetic', optionalBody: true)
  Future<Response<ApiResponseDto>> updateProfileAesthetic(
    @Query('ids') String ids, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/brand')
  Future<Response<ApiResponseDto>> getBrands({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @POST(path: '/brand', optionalBody: true)
  Future<Response<ApiResponseDto>> updateProfileBrands(
    @Query('ids') String ids, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/child-theme')
  Future<Response<ApiResponseDto>> getChildThemes({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @POST(path: '/child-theme', optionalBody: true)
  Future<Response<ApiResponseDto>> updateChildProfileTheme(
    @Query('ids') String ids, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  static ProfilePreferencesApiClient create([ChopperClient? client]) => _$ProfilePreferencesApiClient(client);
}
