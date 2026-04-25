// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wardrobe_category_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WardrobeCategoryEntity _$WardrobeCategoryEntityFromJson(
  Map<String, dynamic> json,
) => WardrobeCategoryEntity(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  baseCategory: json['supercategory'] == null
      ? null
      : WardrobeBaseCategoryEntity.fromJson(
          json['supercategory'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$WardrobeCategoryEntityToJson(
  WardrobeCategoryEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'supercategory': instance.baseCategory,
};
