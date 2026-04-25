import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_base_category_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_category_entity.dart';

part 'wardrobe_subcategory_entity.g.dart';

@JsonSerializable()
class WardrobeSubcategoryEntity extends WardrobeBaseCategoryEntity {
  final WardrobeCategoryEntity? category;

  WardrobeSubcategoryEntity({
    required super.id,
    required super.name,
    this.category,
  });

  factory WardrobeSubcategoryEntity.fromJson(Map<String, dynamic> json) => _$WardrobeSubcategoryEntityFromJson(json);
  Map<String, dynamic> subcategoryToJson() => _$WardrobeSubcategoryEntityToJson(this);
}
