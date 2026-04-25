import 'package:chopper/chopper.dart';
import 'package:trendo/src/domain/models/dtos/api_dto.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';

part 'shopping_api_client.chopper.dart';

@ChopperApi()
abstract class ShoppingApiClient extends ChopperService {
  @GET(path: '/shopping/products')
  Future<Response<ApiResponseDto>> getProducts(
    @QueryMap() Map<String, dynamic> query, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @GET(path: '/wishlist/products')
  Future<Response<ApiResponseDto>> getFavourites({@Tag() ApiClientTagEntity tag = const ApiClientTagEntity()});

  @POST(path: '/wishlist/add')
  Future<Response<ApiResponseDto>> addToFavourites(
    @Body() Map<String, dynamic> body, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  @DELETE(path: '/wishlist/{id}')
  Future<Response<ApiResponseDto>> removeFavourite(
    @Path('id') int id, {
    @Tag() ApiClientTagEntity tag = const ApiClientTagEntity(),
  });

  static ShoppingApiClient create([ChopperClient? client]) => _$ShoppingApiClient(client);
}
