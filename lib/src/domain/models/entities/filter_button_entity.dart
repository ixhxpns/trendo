import 'package:json_annotation/json_annotation.dart';

part 'filter_button_entity.g.dart';

@JsonSerializable()
class FilterButtonEntity {
  final int id;
  final String label;

  FilterButtonEntity({
    required this.id,
    required this.label,
  });

  factory FilterButtonEntity.fromJson(Map<String, dynamic> json) => _$FilterButtonEntityFromJson(json);
  Map<String, dynamic> toJson() => _$FilterButtonEntityToJson(this);
}
