// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wardrobe_item_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WardrobeItemEntity _$WardrobeItemEntityFromJson(Map<String, dynamic> json) =>
    WardrobeItemEntity(
      id: (json['id'] as num).toInt(),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      name: json['name'] as String,
      colors: (json['colors'] as List<dynamic>?)
          ?.map(
            (e) => ProfilePreferencesEntity.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      pattern: json['pattern'] as String,
      brand: json['brand'] as String?,
      image: json['image'] as String,
      description: json['description'] as String?,
      subcategory: json['subcategory'] == null
          ? null
          : WardrobeSubcategoryEntity.fromJson(
              json['subcategory'] as Map<String, dynamic>,
            ),
      user: json['user'] == null
          ? null
          : ProfileEntity.fromJson(json['user'] as Map<String, dynamic>),
      numberOfWears: (json['wearsCount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$WardrobeItemEntityToJson(WardrobeItemEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'name': instance.name,
      'colors': instance.colors,
      'pattern': instance.pattern,
      'brand': instance.brand,
      'image': instance.image,
      'description': instance.description,
      'subcategory': instance.subcategory,
      'user': instance.user,
      'wearsCount': instance.numberOfWears,
    };
