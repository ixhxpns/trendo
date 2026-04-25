import 'package:chopper/chopper.dart';
import 'package:trendo/src/domain/models/dtos/api_dto.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';
import 'package:trendo/src/enums/api_client_tag_enum.dart';

part 'auth_api_client.chopper.dart';

@ChopperApi()
abstract class AuthApiClient extends ChopperService {
  @POST(path: '/auth/login')
  Future<Response<ApiResponseDto>> signIn(@Body() Map<String, dynamic> data, {@Tag() ApiClientTagEntity tag = const ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual)});

  @POST(path: '/auth/signup')
  Future<Response<ApiResponseDto>> signUp(@Body() Map<String, dynamic> data, {@Tag() ApiClientTagEntity tag = const ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual)});

  @POST(path: '/auth/google')
  Future<Response<ApiResponseDto>> signInWithGoogle(@Body() Map<String, dynamic> data, {@Tag() ApiClientTagEntity tag = const ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual)});

  @POST(path: '/auth/apple')
  Future<Response<ApiResponseDto>> signInWithApple(@Body() Map<String, dynamic> data, {@Tag() ApiClientTagEntity tag = const ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual)});

  @POST(path: '/auth/refresh')
  Future<Response<ApiResponseDto>> refreshToken(@Body() Map<String, dynamic> token, {@Tag() ApiClientTagEntity tag = const ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual)});

  @POST(path: '/auth/forgot')
  Future<Response<ApiResponseDto>> forgotPassword(@Body() Map<String, dynamic> emailPayload, {@Tag() ApiClientTagEntity tag = const ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual)});

  @POST(path: '/code/reset')
  Future<Response<ApiResponseDto>> resetPassword(@Body() Map<String, dynamic> payload, {@Tag() ApiClientTagEntity tag = const ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual)});

  @GET(path: '/code/check/reset/{code}')
  Future<Response<ApiResponseDto>> checkResetPasswordCode(
    @Path('code') String code, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual),
  });

  static AuthApiClient create([ChopperClient? client]) => _$AuthApiClient(client);
}
