import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trendo/src/bloc/shopping/shopping_state.dart';
import 'package:trendo/src/domain/models/dtos/shopping_dto.dart';
import 'package:trendo/src/domain/models/entities/shopping_product_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_category_entity.dart';
import 'package:trendo/src/domain/repositories/profile_preferences_repository.dart';
import 'package:trendo/src/domain/repositories/shopping_repository.dart';
import 'package:trendo/src/domain/repositories/wardrobe_repository.dart';
import 'package:trendo/src/domain/services/logger_service.dart';
import 'package:trendo/src/enums/data_source_enum.dart';
import 'package:trendo/src/enums/gender_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/domain/interfaces/reset_state_interface.dart';

final class ShoppingCubit extends Cubit<ShoppingState> implements ResetStateInterface {
  ShoppingCubit({
    required ShoppingRepository shoppingRepository,
    required WardrobeRepository wardrobeRepository,
    required ProfilePreferencesRepository preferencesRepository,
  })  : _shoppingRepository = shoppingRepository,
        _wardrobeRepository = wardrobeRepository,
        _preferencesRepository = preferencesRepository,
        super(const ShoppingState());

  final ShoppingRepository _shoppingRepository;
  final WardrobeRepository _wardrobeRepository;
  final ProfilePreferencesRepository _preferencesRepository;
  final LoggerService _logger = LoggerService(name: 'Shopping Cubit');

  @override
  void resetState({bool clearStorage = true}) {
    if (clearStorage) {
      _shoppingRepository.clearShoppingStorage();
    }
    emit(const ShoppingState());
  }

  set filterParams(ShoppingDto? params) {
    emit(state.copyWith(filterParams: () => params));
  }

  set priceFilterValue(RangeValues values) {
    emit(state.copyWith(priceFilterValue: values));
  }

  Future<void> getProductSections({required Gender gender, DataSource getFrom = DataSource.storage}) async {
    try {
      final mainSections = [...state.mainSections];
      for (int i = 0; i < mainSections.length; i++) {
        if (i != 0) {
          await Future.delayed(const Duration(seconds: 1));
        }
        final products = await _shoppingRepository.getAllProducts(ShoppingDto(category: mainSections[i].title, discount: i == 0, gender: gender), saveToStorage: true, getFrom: getFrom);
        final newSection = mainSections[i].copyWith(products: products);
        mainSections[i] = newSection;
        emit(state.copyWith(mainSections: [...mainSections]));
      }
    } catch (error) {
      _logger.logError(method: 'getProductSections', message: error.toString());
    }
  }

  Future<void> getProductsByParams({DataSource getFrom = DataSource.server, bool isSubcategory = false}) async {
    try {
      emit(state.copyWith(gettingFilteredStatus: GeneralStatus.loading));
      List<ShoppingProductEntity> products = await _shoppingRepository.getAllProducts(state.filterParams!, getFrom: getFrom, isSubcategory: isSubcategory);
      if (state.priceFilterValue != RangeValues(0, 0)) {
        products = products
            .where((e) =>
                (double.parse(e.price?.substring(1, e.price?.length) ?? '')) >= state.priceFilterValue.start &&
                (double.parse(e.price?.substring(1, e.price?.length) ?? '')) <= state.priceFilterValue.end)
            .toList();
      }
      emit(state.copyWith(filteredProducts: products, gettingFilteredStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'getProductsByParams', message: error.toString());
      emit(state.copyWith(gettingFilteredStatus: GeneralStatus.error));
    }
  }

  Future<void> getSearchSuggestions(String query) async {
    try {
      List<WardrobeCategoryEntity> suggestions = [];
      if (query.length > 1) {
        final categories = await _wardrobeRepository.getAllItemCategories();
        suggestions = categories.where((category) => category.name.toLowerCase().contains(query.toLowerCase())).toList();
      }
      emit(state.copyWith(suggestedSearchCategories: suggestions));
    } catch (error) {
      _logger.logError(method: 'getSearchSuggestions', message: error.toString());
    }
  }

  Future<void> getProductSubcategories(String category, {DataSource getFrom = DataSource.storage}) async {
    try {
      final subcategories = await _wardrobeRepository.getAllItemSubcategories(getFrom);
      final filteredSubcategories = subcategories.where((subcategory) => subcategory.category!.name == category).toList();
      emit(state.copyWith(productSubcategories: filteredSubcategories));
    } catch (error) {
      _logger.logError(method: 'getProductSubcategories', message: error.toString());
    }
  }

  Future<void> getProductBrands() async {
    try {
      final brands = await _preferencesRepository.getBrands();
      emit(state.copyWith(productBrands: brands));
    } catch (error) {
      _logger.logError(method: 'getProductBrands', message: error.toString());
    }
  }

  Future<void> getFavouriteProducts([DataSource getFrom = DataSource.storage]) async {
    try {
      final favourites = await _shoppingRepository.getFavouriteProducts(getFrom);
      emit(state.copyWith(favouriteProducts: favourites));
    } catch (error) {
      _logger.logError(method: 'getFavouriteProducts', message: error.toString());
    }
  }

  Future<void> addFavouriteProduct(ShoppingProductEntity product) async {
    try {
      if (state.addingFavouriteStatus == GeneralStatus.loading) return;
      final currentFavourites = [...state.favouriteProducts];
      currentFavourites.add(product.copyWith(isFavourite: true));
      emit(state.copyWith(addingFavouriteStatus: GeneralStatus.loading, favouriteProducts: currentFavourites));
      final favorites = await _shoppingRepository.addFavouriteProduct(product);
      emit(state.copyWith(favouriteProducts: favorites, addingFavouriteStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'addFavouriteProduct', message: error.toString());
      emit(state.copyWith(addingFavouriteStatus: GeneralStatus.error));
    }
  }

  Future<void> removeFavouriteProduct(int id) async {
    try {
      if (state.deletingFavouriteStatus == GeneralStatus.loading) return;
      emit(state.copyWith(deletingFavouriteStatus: GeneralStatus.loading));
      final favourites = await _shoppingRepository.removeFavouriteProduct(id);
      emit(state.copyWith(favouriteProducts: favourites, deletingFavouriteStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'removeFavouriteProduct', message: error.toString());
      emit(state.copyWith(deletingFavouriteStatus: GeneralStatus.error));
    }
  }

// Init screen states
  Future<void> initShoppingOverviewState(Gender gender) async {
    await getFavouriteProducts();
    await getProductSections(gender: gender);
  }

  void initShoppingCategoryState() {
    getProductBrands();
    getProductSubcategories(state.filterParams?.category ?? '');
  }
}
