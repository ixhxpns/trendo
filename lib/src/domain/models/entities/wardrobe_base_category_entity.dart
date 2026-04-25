import 'package:json_annotation/json_annotation.dart';

part 'wardrobe_base_category_entity.g.dart';

@JsonSerializable()
class WardrobeBaseCategoryEntity {
  final int id;
  final String name;

  WardrobeBaseCategoryEntity({
    required this.id,
    required this.name,
  });

  factory WardrobeBaseCategoryEntity.fromJson(Map<String, dynamic> json) => _$WardrobeBaseCategoryEntityFromJson(json);
  Map<String, dynamic> toJson() => _$WardrobeBaseCategoryEntityToJson(this);
}