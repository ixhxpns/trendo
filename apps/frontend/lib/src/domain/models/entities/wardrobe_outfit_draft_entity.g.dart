// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wardrobe_outfit_draft_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WardrobeOutfitDraftEntity _$WardrobeOutfitDraftEntityFromJson(
  Map<String, dynamic> json,
) => WardrobeOutfitDraftEntity(
  occasionId: (json['occasionId'] as num).toInt(),
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const [],
  image: json['image'] as String?,
  outfitId: (json['outfitId'] as num?)?.toInt(),
);

Map<String, dynamic> _$WardrobeOutfitDraftEntityToJson(
  WardrobeOutfitDraftEntity instance,
) => <String, dynamic>{
  'occasionId': instance.occasionId,
  'items': instance.items,
  'image': instance.image,
  'outfitId': instance.outfitId,
};
