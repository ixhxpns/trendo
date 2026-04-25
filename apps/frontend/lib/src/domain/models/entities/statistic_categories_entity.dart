import 'package:json_annotation/json_annotation.dart';

part 'statistic_categories_entity.g.dart';

@JsonSerializable()
class StatisticCategoriesEntity {
  @JsonKey(name: 'totalItems')
  final int total;
  @JsonKey(name: 'supercategories')
  final List<StatisticCategoryItemEntity> categories;

  const StatisticCategoriesEntity({required this.total, required this.categories});

  factory StatisticCategoriesEntity.fromJson(Map<String, dynamic> json) => _$StatisticCategoriesEntityFromJson(json);

  Map<String, dynamic> toJson() => _$StatisticCategoriesEntityToJson(this);
}

@JsonSerializable()
class StatisticCategoryItemEntity {
  @JsonKey(name: 'supercategory')
  final String name;
  final String count;
  @JsonKey(
    name: 'percentage',
    fromJson: _fromJson,
    toJson: _toJson,
  )
  final int percent;

  const StatisticCategoryItemEntity({required this.name, required this.count, required this.percent});

  factory StatisticCategoryItemEntity.fromJson(Map<String, dynamic> json) => _$StatisticCategoryItemEntityFromJson(json);

  Map<String, dynamic> toJson() => _$StatisticCategoryItemEntityToJson(this);

  static int _fromJson(double number) => number.round();

  static double _toJson(int number) => number.toDouble();
}
