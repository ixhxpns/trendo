// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_preferences_brand_category_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandCategoryProfilePreferencesEntity
_$BrandCategoryProfilePreferencesEntityFromJson(Map<String, dynamic> json) =>
    BrandCategoryProfilePreferencesEntity(
      name: json['name'] as String,
      brands: (json['brands'] as List<dynamic>)
          .map(
            (e) => ProfilePreferencesEntity.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );

Map<String, dynamic> _$BrandCategoryProfilePreferencesEntityToJson(
  BrandCategoryProfilePreferencesEntity instance,
) => <String, dynamic>{'name': instance.name, 'brands': instance.brands};
