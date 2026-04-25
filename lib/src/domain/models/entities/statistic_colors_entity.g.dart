// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistic_colors_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticColorsEntity _$StatisticColorsEntityFromJson(
  Map<String, dynamic> json,
) => StatisticColorsEntity(
  mostWornColor: json['mostWornColor'] == null
      ? null
      : StatisticColorItemEntity.fromJson(
          json['mostWornColor'] as Map<String, dynamic>,
        ),
  favouriteColorRecently: json['favouriteColorRecently'] == null
      ? null
      : StatisticColorItemEntity.fromJson(
          json['favouriteColorRecently'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$StatisticColorsEntityToJson(
  StatisticColorsEntity instance,
) => <String, dynamic>{
  'mostWornColor': instance.mostWornColor,
  'favouriteColorRecently': instance.favouriteColorRecently,
};

StatisticColorItemEntity _$StatisticColorItemEntityFromJson(
  Map<String, dynamic> json,
) => StatisticColorItemEntity(
  color: const StringToColorConverter().fromJson(json['hex'] as String),
  colorName: json['color'] as String,
  wearCount: json['wearCount'] as String?,
);

Map<String, dynamic> _$StatisticColorItemEntityToJson(
  StatisticColorItemEntity instance,
) => <String, dynamic>{
  'hex': const StringToColorConverter().toJson(instance.color),
  'color': instance.colorName,
  'wearCount': instance.wearCount,
};
