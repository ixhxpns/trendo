import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/domain/models/entities/statistic_categories_entity.dart';
import 'package:trendo/src/domain/models/entities/statistic_colors_entity.dart';
import 'package:trendo/src/domain/models/entities/statistic_occasions_entity.dart';
import 'package:trendo/src/domain/models/entities/statistic_wardrobe_items_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_item_entity.dart';

part 'profile_statistics_entity.g.dart';

@JsonSerializable()
class ProfileStatisticsEntity {
  @JsonKey(name: 'colorStatistics')
  final StatisticColorsEntity colors;
  @JsonKey(name: 'occasionStatistics')
  final StatisticOccasionsEntity occasions;
  @JsonKey(name: 'itemsByWearCount')
  final StatisticWardrobeItemsEntity wardrobeItems;
  @JsonKey(name: 'supercategoryStatistics')
  final StatisticCategoriesEntity categories;
  @JsonKey(name: 'forgottenfor60daysItems')
  final List<WardrobeItemEntity> forgottenWardrobeItems;

  const ProfileStatisticsEntity({
    required this.colors,
    required this.occasions,
    required this.wardrobeItems,
    required this.categories,
    required this.forgottenWardrobeItems,
  });

  factory ProfileStatisticsEntity.fromJson(Map<String, dynamic> json) => _$ProfileStatisticsEntityFromJson(json);
  Map<String, dynamic> toJson() => _$ProfileStatisticsEntityToJson(this);
}