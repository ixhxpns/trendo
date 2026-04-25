import 'dart:io';
import 'package:chopper/chopper.dart';
import 'package:http/http.dart' show MultipartFile;
import 'package:trendo/src/domain/models/dtos/api_dto.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';

part 'wardrobe_api_client.chopper.dart';

@ChopperApi()
abstract class WardrobeApiClient extends ChopperService {
  @GET(path: '/item/default')
  Future<Response<ApiResponseDto>> getBasicItems({
    @QueryMap() Map<String, dynamic>? queryParams,
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/item/defaultArray')
  Future<Response<ApiResponseDto>> addBasicItemsToProfile(
    @Body() Map<String, List<int>> itemIds, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/item')
  Future<Response<ApiResponseDto>> getProfileItems({
    @QueryMap() Map<String, dynamic>? queryParams,
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/item/{id}')
  Future<Response<ApiResponseDto>> getProfileItem(
    @Path('id') int itemId, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @DELETE(path: '/item/{id}')
  Future<Response<ApiResponseDto>> deleteProfileItem(
    @Path('id') int itemId, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/item/recognition', headers: {HttpHeaders.contentTypeHeader: 'multipart/form-data'})
  @multipart
  Future<Response<ApiResponseDto>> analyzeItemByAI(
    @PartFile() MultipartFile image, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/item', headers: {HttpHeaders.contentTypeHeader: 'multipart/form-data'})
  @multipart
  Future<Response<ApiResponseDto>> addProfileItem(
    @PartMap() List<PartValue> item, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/item/{id}', headers: {HttpHeaders.contentTypeHeader: 'multipart/form-data'})
  @multipart
  Future<Response<ApiResponseDto>> updateProfileItem(
    @Path('id') int itemId,
    @PartMap() List<PartValue> item, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/outfit')
  Future<Response<ApiResponseDto>> getProfileOutfits({
    @QueryMap() Map<String, dynamic>? queryParams,
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/outfit/{id}')
  Future<Response<ApiResponseDto>> getProfileOutfit(
    @Path('id') int outfitId, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/outfit')
  Future<Response<ApiResponseDto>> addProfileOutfit(
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @POST(path: '/outfit/{id}')
  Future<Response<ApiResponseDto>> updateProfileOutfit(
    @Path('id') int outfitId,
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/outfit/recommendation/{occasionId}')
  Future<Response<ApiResponseDto>> generateProfileOutfitFromAllItems(
    @Path('occasionId') int occasionId,
    @Query('photo') String photoUrl, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/outfit/recommendation/selected/{occasionId}')
  Future<Response<ApiResponseDto>> generateProfileOutfitFromSelectedItems(
    @Path('occasionId') int occasionId,
    @Query('itemIds') String itemIds,
    @Query('photo') String photoUrl, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @DELETE(path: '/outfit/{id}')
  Future<Response<ApiResponseDto>> deleteProfileOutfit(
    @Path('id') int outfitId, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/supercategory')
  Future<Response<ApiResponseDto>> getAllItemBaseCategories({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @GET(path: '/supercategory/my')
  Future<Response<ApiResponseDto>> getProfileItemBaseCategories({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @GET(path: '/category')
  Future<Response<ApiResponseDto>> getAllItemCategories({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @GET(path: '/category/my')
  Future<Response<ApiResponseDto>> getProfileItemCategories({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @GET(path: '/subcategory')
  Future<Response<ApiResponseDto>> getAllItemSubcategories({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @GET(path: '/subcategory/my')
  Future<Response<ApiResponseDto>> getProfileItemSubcategories({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @GET(path: '/occasion')
  Future<Response<ApiResponseDto>> getAllOccasions({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @GET(path: '/occasion/my')
  Future<Response<ApiResponseDto>> getProfileOccasions({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  static WardrobeApiClient create([ChopperClient? client]) => _$WardrobeApiClient(client);
}
