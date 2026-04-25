import 'dart:io';
import 'package:chopper/chopper.dart';
import 'package:trendo/src/domain/models/dtos/api_dto.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';

part 'non_auth_ai_stylist_api_client.chopper.dart';

@ChopperApi()
abstract class NonAuthAiStylistApiClient extends ChopperService {
  @POST(
    path: '/outfit-check/non-auth-recommendation/{occasionId}',
    headers: {HttpHeaders.contentTypeHeader: 'multipart/form-data'},
  )
  @multipart
  Future<Response<ApiResponseDto>> nonAuthAiStylistCheck(
    @Path('occasionId') int occasionId,
    @PartMap() List<PartValue> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  static NonAuthAiStylistApiClient create([ChopperClient? client]) => _$NonAuthAiStylistApiClient(client);
}
