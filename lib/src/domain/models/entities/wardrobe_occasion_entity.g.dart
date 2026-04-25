// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wardrobe_occasion_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WardrobeOccasionEntity _$WardrobeOccasionEntityFromJson(
  Map<String, dynamic> json,
) => WardrobeOccasionEntity(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  description: json['description'] as String,
  image: json['imageUrl'] as String,
);

Map<String, dynamic> _$WardrobeOccasionEntityToJson(
  WardrobeOccasionEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'imageUrl': instance.image,
};
