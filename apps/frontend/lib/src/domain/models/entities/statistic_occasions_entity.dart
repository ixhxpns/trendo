import 'package:json_annotation/json_annotation.dart';

part 'statistic_occasions_entity.g.dart';

@JsonSerializable()
class StatisticOccasionsEntity {
  final StatisticOccasionItemEntity? mostWornOccasion;
  final StatisticOccasionItemEntity? leastWornOccasion;

  const StatisticOccasionsEntity({
    required this.mostWornOccasion,
    required this.leastWornOccasion,
  });

  factory StatisticOccasionsEntity.fromJson(Map<String, dynamic> json) => _$StatisticOccasionsEntityFromJson(json);

  Map<String, dynamic> toJson() => _$StatisticOccasionsEntityToJson(this);
}

@JsonSerializable()
class StatisticOccasionItemEntity {
  final int id;
  final String name;
  @JsonKey(name: 'imageUrl')
  final String icon;

  const StatisticOccasionItemEntity({
    required this.id,
    required this.name,
    required this.icon,
  });

  factory StatisticOccasionItemEntity.fromJson(Map<String, dynamic> json) => _$StatisticOccasionItemEntityFromJson(json);

  Map<String, dynamic> toJson() => _$StatisticOccasionItemEntityToJson(this);
}
