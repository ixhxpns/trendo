// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wardrobe_new_outfit_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WardrobeNewOutfitDto _$WardrobeNewOutfitDtoFromJson(
  Map<String, dynamic> json,
) => WardrobeNewOutfitDto(
  name: json['name'] as String,
  itemIds: (json['itemIds'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  occasionId: (json['occasionId'] as num).toInt(),
  image: json['image'] as String?,
);

Map<String, dynamic> _$WardrobeNewOutfitDtoToJson(
  WardrobeNewOutfitDto instance,
) => <String, dynamic>{
  'name': instance.name,
  'itemIds': instance.itemIds,
  'occasionId': instance.occasionId,
  'image': instance.image,
};
