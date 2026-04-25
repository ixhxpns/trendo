// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistic_categories_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticCategoriesEntity _$StatisticCategoriesEntityFromJson(
  Map<String, dynamic> json,
) => StatisticCategoriesEntity(
  total: (json['totalItems'] as num).toInt(),
  categories: (json['supercategories'] as List<dynamic>)
      .map(
        (e) => StatisticCategoryItemEntity.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$StatisticCategoriesEntityToJson(
  StatisticCategoriesEntity instance,
) => <String, dynamic>{
  'totalItems': instance.total,
  'supercategories': instance.categories,
};

StatisticCategoryItemEntity _$StatisticCategoryItemEntityFromJson(
  Map<String, dynamic> json,
) => StatisticCategoryItemEntity(
  name: json['supercategory'] as String,
  count: json['count'] as String,
  percent: StatisticCategoryItemEntity._fromJson(
    (json['percentage'] as num).toDouble(),
  ),
);

Map<String, dynamic> _$StatisticCategoryItemEntityToJson(
  StatisticCategoryItemEntity instance,
) => <String, dynamic>{
  'supercategory': instance.name,
  'count': instance.count,
  'percentage': StatisticCategoryItemEntity._toJson(instance.percent),
};
