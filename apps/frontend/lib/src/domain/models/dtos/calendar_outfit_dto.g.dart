// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_outfit_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CalendarOutfitDto _$CalendarOutfitDtoFromJson(Map<String, dynamic> json) =>
    CalendarOutfitDto(
      outfitId: (json['outfitId'] as num?)?.toInt(),
      occasionId: (json['occasionId'] as num?)?.toInt(),
      wearAt: (json['wearAt'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CalendarOutfitDtoToJson(CalendarOutfitDto instance) =>
    <String, dynamic>{
      'outfitId': instance.outfitId,
      'occasionId': instance.occasionId,
      'wearAt': instance.wearAt,
    };
