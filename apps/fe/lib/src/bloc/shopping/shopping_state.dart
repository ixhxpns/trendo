import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:trendo/src/domain/models/dtos/shopping_dto.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';
import 'package:trendo/src/domain/models/entities/shopping_product_entity.dart';
import 'package:trendo/src/domain/models/entities/shopping_section_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_category_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_subcategory_entity.dart';
import 'package:trendo/src/enums/general_status_enum.dart';

class ShoppingState extends Equatable {
  const ShoppingState({
    this.mainSections = const [
      ShoppingSectionEntity(title: 'Outwear'),
      ShoppingSectionEntity(title: 'Hoodie'),
      ShoppingSectionEntity(title: 'T-Shirt'),
      ShoppingSectionEntity(title: 'Pants'),
      ShoppingSectionEntity(title: 'Shoes'),
      ShoppingSectionEntity(title: 'Hat'),
      ShoppingSectionEntity(title: 'Jewelry'),
    ],
    this.favouriteProducts = const [],
    this.filteredProducts = const [],
    this.productSubcategories = const [],
    this.suggestedSearchCategories = const [],
    this.filterParams,
    this.productBrands = const [],
    this.gettingFilteredStatus = GeneralStatus.initial,
    this.addingFavouriteStatus = GeneralStatus.initial,
    this.deletingFavouriteStatus = GeneralStatus.initial,
    this.priceFilterValue = const RangeValues(0, 0),
  });

  final List<ShoppingSectionEntity> mainSections;
  final List<ShoppingProductEntity> favouriteProducts;
  final List<ShoppingProductEntity> filteredProducts;
  final List<WardrobeSubcategoryEntity> productSubcategories;
  final ShoppingDto? filterParams;
  final List<ProfilePreferencesEntity> productBrands;
  final List<WardrobeCategoryEntity> suggestedSearchCategories;
  final GeneralStatus gettingFilteredStatus;
  final GeneralStatus addingFavouriteStatus;
  final GeneralStatus deletingFavouriteStatus;
  final RangeValues priceFilterValue;

  ShoppingState copyWith({
    List<ShoppingSectionEntity>? mainSections,
    List<ShoppingProductEntity>? favouriteProducts,
    List<ShoppingProductEntity>? filteredProducts,
    List<WardrobeSubcategoryEntity>? productSubcategories,
    List<WardrobeCategoryEntity>? suggestedSearchCategories,
    ShoppingDto? Function()? filterParams,
    List<ProfilePreferencesEntity>? productBrands,
    GeneralStatus? gettingFilteredStatus,
    GeneralStatus? addingFavouriteStatus,
    GeneralStatus? deletingFavouriteStatus,
    RangeValues? priceFilterValue,
  }) {
    if (mainSections != null) {
      mainSections = _markFavouriteProductsInSection(mainSections, this.favouriteProducts);
    } else if (filteredProducts != null) {
      filteredProducts = _markFavouriteProducts(filteredProducts, this.favouriteProducts);
    } else if (favouriteProducts != null) {
      mainSections = _markFavouriteProductsInSection(this.mainSections, favouriteProducts);
      if (this.filteredProducts.isNotEmpty) {
        filteredProducts = _markFavouriteProducts(this.filteredProducts, favouriteProducts);
      }
    }
    return ShoppingState(
      mainSections: mainSections ?? this.mainSections,
      favouriteProducts: favouriteProducts ?? this.favouriteProducts,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      productSubcategories: productSubcategories ?? this.productSubcategories,
      suggestedSearchCategories: suggestedSearchCategories ?? this.suggestedSearchCategories,
      filterParams: filterParams != null ? filterParams() : this.filterParams,
      productBrands: productBrands ?? this.productBrands,
      gettingFilteredStatus: gettingFilteredStatus ?? this.gettingFilteredStatus,
      addingFavouriteStatus: addingFavouriteStatus ?? this.addingFavouriteStatus,
      deletingFavouriteStatus: deletingFavouriteStatus ?? this.deletingFavouriteStatus,
      priceFilterValue: priceFilterValue ?? this.priceFilterValue,
    );
  }

  @override
  List<Object?> get props => [
        mainSections,
        favouriteProducts,
        filteredProducts,
        filterParams,
        productSubcategories,
        productBrands,
        suggestedSearchCategories,
        addingFavouriteStatus,
        deletingFavouriteStatus,
        gettingFilteredStatus,
        priceFilterValue,
      ];
}

List<ShoppingSectionEntity> _markFavouriteProductsInSection(List<ShoppingSectionEntity> mainSections, List<ShoppingProductEntity> favouriteProducts) {
  return mainSections.map((section) {
    if (section.products?.isNotEmpty ?? false) {
      final newProducts = section.products!.map((product) {
        final int favouriteIndex = favouriteProducts.indexWhere((favourite) => favourite.link == product.link);
        return product.copyWith(isFavourite: favouriteIndex != -1, id: favouriteIndex != -1 ? favouriteProducts[favouriteIndex].id : null);
      }).toList();
      return section.copyWith(products: newProducts);
    }
    return section;
  }).toList();
}

List<ShoppingProductEntity> _markFavouriteProducts(List<ShoppingProductEntity> productList, List<ShoppingProductEntity> favouriteProducts) {
  return productList.map((product) {
    final int favouriteIndex = favouriteProducts.indexWhere((favourite) => favourite.link == product.link);
    return product.copyWith(isFavourite: favouriteIndex != -1, id: favouriteIndex != -1 ? favouriteProducts[favouriteIndex].id : null);
  }).toList();
}
