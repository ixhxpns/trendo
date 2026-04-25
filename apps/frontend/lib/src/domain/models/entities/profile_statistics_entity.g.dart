// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_statistics_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileStatisticsEntity _$ProfileStatisticsEntityFromJson(
  Map<String, dynamic> json,
) => ProfileStatisticsEntity(
  colors: StatisticColorsEntity.fromJson(
    json['colorStatistics'] as Map<String, dynamic>,
  ),
  occasions: StatisticOccasionsEntity.fromJson(
    json['occasionStatistics'] as Map<String, dynamic>,
  ),
  wardrobeItems: StatisticWardrobeItemsEntity.fromJson(
    json['itemsByWearCount'] as Map<String, dynamic>,
  ),
  categories: StatisticCategoriesEntity.fromJson(
    json['supercategoryStatistics'] as Map<String, dynamic>,
  ),
  forgottenWardrobeItems: (json['forgottenfor60daysItems'] as List<dynamic>)
      .map((e) => WardrobeItemEntity.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ProfileStatisticsEntityToJson(
  ProfileStatisticsEntity instance,
) => <String, dynamic>{
  'colorStatistics': instance.colors,
  'occasionStatistics': instance.occasions,
  'itemsByWearCount': instance.wardrobeItems,
  'supercategoryStatistics': instance.categories,
  'forgottenfor60daysItems': instance.forgottenWardrobeItems,
};
