import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/helpers/converters/string_to_color_converter.dart';

part 'statistic_colors_entity.g.dart';

@JsonSerializable()
class StatisticColorsEntity {
  final StatisticColorItemEntity? mostWornColor;
  final StatisticColorItemEntity? favouriteColorRecently;

  const StatisticColorsEntity({
    required this.mostWornColor,
    required this.favouriteColorRecently,
});

  factory StatisticColorsEntity.fromJson(Map<String, dynamic> json) => _$StatisticColorsEntityFromJson(json);
  Map<String, dynamic> toJson() => _$StatisticColorsEntityToJson(this);
}

@JsonSerializable()
class StatisticColorItemEntity {
  @JsonKey(name: 'hex')
  @StringToColorConverter()
  final Color color;
  @JsonKey(name: 'color')
  final String colorName;
  final String? wearCount;

  const StatisticColorItemEntity({
    required this.color,
    required this.colorName,
    this.wearCount
});

  factory StatisticColorItemEntity.fromJson(Map<String, dynamic> json) => _$StatisticColorItemEntityFromJson(json);
  Map<String, dynamic> toJson() => _$StatisticColorItemEntityToJson(this);
}