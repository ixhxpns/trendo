import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_occasion_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_outfit_entity.dart';
import 'package:trendo/src/helpers/converters/string_to_date_only_converter.dart';

part 'calendar_outfit_entity.g.dart';

@JsonSerializable()
class CalendarOutfitEntity {
  final int id;
  @StringToDateOnlyConverter()
  final DateTime wearAt;
  final WardrobeOutfitEntity outfit;
  final WardrobeOccasionEntity occasion;

  const CalendarOutfitEntity({
    required this.id,
    required this.wearAt,
    required this.outfit,
    required this.occasion,
  });

  factory CalendarOutfitEntity.fromJson(Map<String, dynamic> json) => _$CalendarOutfitEntityFromJson(json);
  Map<String, dynamic> toJson() => _$CalendarOutfitEntityToJson(this);
}