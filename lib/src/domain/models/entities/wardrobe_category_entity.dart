import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_base_category_entity.dart';

part 'wardrobe_category_entity.g.dart';

@JsonSerializable()
class WardrobeCategoryEntity extends WardrobeBaseCategoryEntity {
  @JsonKey(name: 'supercategory')
  final WardrobeBaseCategoryEntity? baseCategory;

  WardrobeCategoryEntity({
    required super.id,
    required super.name,
    this.baseCategory,
  });

  factory WardrobeCategoryEntity.fromJson(Map<String, dynamic> json) => _$WardrobeCategoryEntityFromJson(json);
  Map<String, dynamic> categoryToJson() => _$WardrobeCategoryEntityToJson(this);
}
