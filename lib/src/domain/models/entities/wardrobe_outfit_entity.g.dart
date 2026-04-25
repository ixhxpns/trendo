// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wardrobe_outfit_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WardrobeOutfitEntity _$WardrobeOutfitEntityFromJson(
  Map<String, dynamic> json,
) => WardrobeOutfitEntity(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  items: (json['items'] as List<dynamic>?)
      ?.map((e) => WardrobeItemEntity.fromJson(e as Map<String, dynamic>))
      .toList(),
  numberOfWears: (json['wearsCount'] as num?)?.toInt() ?? 0,
  image: json['image'] as String?,
  user: json['user'] == null
      ? null
      : ProfileEntity.fromJson(json['user'] as Map<String, dynamic>),
  occasion: json['occasion'] == null
      ? null
      : WardrobeOccasionEntity.fromJson(
          json['occasion'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$WardrobeOutfitEntityToJson(
  WardrobeOutfitEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'items': instance.items,
  'wearsCount': instance.numberOfWears,
  'image': instance.image,
  'user': instance.user,
  'occasion': instance.occasion,
};
