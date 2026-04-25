// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistic_wardrobe_items_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatisticWardrobeItemsEntity _$StatisticWardrobeItemsEntityFromJson(
  Map<String, dynamic> json,
) => StatisticWardrobeItemsEntity(
  mostWornItems: (json['mostWornItems'] as List<dynamic>)
      .map((e) => WardrobeItemEntity.fromJson(e as Map<String, dynamic>))
      .toList(),
  leastWornItems: (json['leastWornItems'] as List<dynamic>)
      .map((e) => WardrobeItemEntity.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$StatisticWardrobeItemsEntityToJson(
  StatisticWardrobeItemsEntity instance,
) => <String, dynamic>{
  'mostWornItems': instance.mostWornItems,
  'leastWornItems': instance.leastWornItems,
};
