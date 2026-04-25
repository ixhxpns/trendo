// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistic_occasions_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticOccasionsEntity _$StatisticOccasionsEntityFromJson(
  Map<String, dynamic> json,
) => StatisticOccasionsEntity(
  mostWornOccasion: json['mostWornOccasion'] == null
      ? null
      : StatisticOccasionItemEntity.fromJson(
          json['mostWornOccasion'] as Map<String, dynamic>,
        ),
  leastWornOccasion: json['leastWornOccasion'] == null
      ? null
      : StatisticOccasionItemEntity.fromJson(
          json['leastWornOccasion'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$StatisticOccasionsEntityToJson(
  StatisticOccasionsEntity instance,
) => <String, dynamic>{
  'mostWornOccasion': instance.mostWornOccasion,
  'leastWornOccasion': instance.leastWornOccasion,
};

StatisticOccasionItemEntity _$StatisticOccasionItemEntityFromJson(
  Map<String, dynamic> json,
) => StatisticOccasionItemEntity(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  icon: json['imageUrl'] as String,
);

Map<String, dynamic> _$StatisticOccasionItemEntityToJson(
  StatisticOccasionItemEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'imageUrl': instance.icon,
};
