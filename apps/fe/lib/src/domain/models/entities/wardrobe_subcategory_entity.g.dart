// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wardrobe_subcategory_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WardrobeSubcategoryEntity _$WardrobeSubcategoryEntityFromJson(
  Map<String, dynamic> json,
) => WardrobeSubcategoryEntity(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  category: json['category'] == null
      ? null
      : WardrobeCategoryEntity.fromJson(
          json['category'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$WardrobeSubcategoryEntityToJson(
  WardrobeSubcategoryEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'category': instance.category,
};
