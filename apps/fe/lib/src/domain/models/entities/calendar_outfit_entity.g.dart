// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_outfit_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CalendarOutfitEntity _$CalendarOutfitEntityFromJson(
  Map<String, dynamic> json,
) => CalendarOutfitEntity(
  id: (json['id'] as num).toInt(),
  wearAt: const StringToDateOnlyConverter().fromJson(json['wearAt'] as String),
  outfit: WardrobeOutfitEntity.fromJson(json['outfit'] as Map<String, dynamic>),
  occasion: WardrobeOccasionEntity.fromJson(
    json['occasion'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$CalendarOutfitEntityToJson(
  CalendarOutfitEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'wearAt': const StringToDateOnlyConverter().toJson(instance.wearAt),
  'outfit': instance.outfit,
  'occasion': instance.occasion,
};
