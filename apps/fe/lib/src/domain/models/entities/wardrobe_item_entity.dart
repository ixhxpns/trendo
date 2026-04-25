import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/domain/models/entities/profile_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_subcategory_entity.dart';

part 'wardrobe_item_entity.g.dart';

@JsonSerializable()
class WardrobeItemEntity {
  final int id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String name;
  final List<ProfilePreferencesEntity>? colors;
  final String pattern;
  final String? brand;
  final String image;
  final String? description;
  final WardrobeSubcategoryEntity? subcategory;
  final ProfileEntity? user;
  @JsonKey(name: 'wearsCount')
  final int numberOfWears;

  WardrobeItemEntity({
    required this.id,
    this.createdAt,
    this.updatedAt,
    required this.name,
    this.colors,
    required this.pattern,
    this.brand,
    required this.image,
    this.description,
    this.subcategory,
    this.user,
    this.numberOfWears = 0,
  });

  factory WardrobeItemEntity.fromJson(Map<String, dynamic> json) => _$WardrobeItemEntityFromJson(json);
  Map<String, dynamic> toJson() => _$WardrobeItemEntityToJson(this);
}
