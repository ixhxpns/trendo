import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_item_entity.dart';
part 'statistic_wardrobe_items_entity.g.dart';

@JsonSerializable()
class StatisticWardrobeItemsEntity {
  final List<WardrobeItemEntity> mostWornItems;
  final List<WardrobeItemEntity> leastWornItems;

  const StatisticWardrobeItemsEntity({
    required this.mostWornItems,
    required this.leastWornItems,
  });

  factory StatisticWardrobeItemsEntity.fromJson(Map<String, dynamic> json) => _$StatisticWardrobeItemsEntityFromJson(json);
  Map<String, dynamic> toJson() => _$StatisticWardrobeItemsEntityToJson(this);
}
