import 'dart:io';
import 'package:chopper/chopper.dart';
import 'package:trendo/src/domain/models/dtos/api_dto.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';

part 'ai_stylist_api_client.chopper.dart';

@ChopperApi()
abstract class AiStylistApiClient extends ChopperService {
  @POST(
    path: '/outfit-check/recommendation/{occasionId}',
    headers: {HttpHeaders.contentTypeHeader: 'multipart/form-data'},
  )
  @multipart
  Future<Response<ApiResponseDto>> aiStylistCheck(
    @Path('occasionId') int occasionId,
    @PartMap() List<PartValue> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/outfit-check')
  Future<Response<ApiResponseDto>> saveOutfitCheck(
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/outfit-check')
  Future<Response<ApiResponseDto>> getAllOutfitCheck({
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/outfit-check/{id}')
  Future<Response<ApiResponseDto>> getSpecificOutfitCheck(
    @Path('id') int itemId, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @DELETE(path: '/outfit-check/{id}')
  Future<Response<ApiResponseDto>> deleteOutfitCheck(
    @Path('id') int itemId, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  static AiStylistApiClient create([ChopperClient? client]) => _$AiStylistApiClient(client);
}
