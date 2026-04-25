import 'package:trendo/src/constants/storage_keys.dart';
import 'package:trendo/src/domain/api_clients/shopping_api_client.dart';
import 'package:trendo/src/domain/models/dtos/shopping_dto.dart';
import 'package:trendo/src/domain/models/entities/shopping_product_entity.dart';
import 'package:trendo/src/domain/services/storage_service.dart';
import 'package:trendo/src/enums/data_source_enum.dart';

final class ShoppingRepository {
  ShoppingRepository({
    required ShoppingApiClient shoppingApiClient,
    required AppStorageService storageService,
  })  : _shoppingApiClient = shoppingApiClient,
        _appStorageService = storageService;

  final ShoppingApiClient _shoppingApiClient;
  final AppStorageService _appStorageService;

  Future<void> clearShoppingStorage() async {
    final keys = await _appStorageService.getKeys();
    if (keys.isNotEmpty) {
      for (final key in keys) {
        if (key.startsWith(AppStorageKeys.shoppingSectionProducts) || key.startsWith(AppStorageKeys.shoppingFavouriteProducts)) {
          await _appStorageService.removeData(key);
        }
      }
    }
  }

  Future<List<ShoppingProductEntity>> getAllProducts(
    ShoppingDto payload, {
    DataSource getFrom = DataSource.server,
    bool saveToStorage = false,
    bool isSubcategory = false,
  }) async {
    final String productStorageKey = '${AppStorageKeys.shoppingSectionProducts}${payload.category}';
    List<ShoppingProductEntity> products = [];
    if (getFrom == DataSource.storage) {
      products = await _appStorageService.getDataList(productStorageKey, fromJson: ShoppingProductEntity.fromJson);
    }
    if (products.isEmpty) {
      final result = await _shoppingApiClient.getProducts(payload.queryMap(isSubcategory: isSubcategory));
      products = (result.body!.data as List<dynamic>).map((item) => ShoppingProductEntity.fromJson(item)).where((product) => product.title != null && product.link != null).toList();
      if (saveToStorage) {
        _appStorageService.setData(productStorageKey, products.map((product) => product.toJson()).toList());
      }
    }
    return products;
  }

  Future<List<ShoppingProductEntity>> getFavouriteProducts([DataSource getFrom = DataSource.storage]) async {
    List<ShoppingProductEntity> favourites = [];
    if (getFrom == DataSource.storage) {
      favourites = await _appStorageService.getDataList<ShoppingProductEntity>(AppStorageKeys.shoppingFavouriteProducts, fromJson: ShoppingProductEntity.fromJson);
    }
    if (favourites.isEmpty) {
      final result = await _shoppingApiClient.getFavourites();
      favourites = (result.body!.data as List<dynamic>).map((item) => ShoppingProductEntity.fromJson({...item, 'isFavourite': true})).toList();
      _appStorageService.setData(AppStorageKeys.shoppingFavouriteProducts, favourites.map((product) => product.toJson()).toList());
    }
    return favourites;
  }

  Future<List<ShoppingProductEntity>> addFavouriteProduct(ShoppingProductEntity product) async {
    final result = await _shoppingApiClient.addToFavourites(product.toJson());
    final favourite = ShoppingProductEntity.fromJson({...result.body!.data, 'isFavourite': true});
    final favourites = await _appStorageService.getDataList<ShoppingProductEntity>(AppStorageKeys.shoppingFavouriteProducts, fromJson: ShoppingProductEntity.fromJson);
    favourites.add(favourite);
    _appStorageService.setData(AppStorageKeys.shoppingFavouriteProducts, favourites.map((product) => product.toJson()).toList());
    return favourites;
  }

  Future<List<ShoppingProductEntity>> removeFavouriteProduct(int id) async {
    _shoppingApiClient.removeFavourite(id);
    final favourites = await _appStorageService.getDataList<ShoppingProductEntity>(AppStorageKeys.shoppingFavouriteProducts, fromJson: ShoppingProductEntity.fromJson);
    favourites.removeWhere((favourite) => favourite.id == id);
    _appStorageService.setData(AppStorageKeys.shoppingFavouriteProducts, favourites.map((product) => product.toJson()).toList());
    return favourites;
  }
}
