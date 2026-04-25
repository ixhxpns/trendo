import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/domain/models/entities/profile_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_item_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_occasion_entity.dart';
part 'wardrobe_outfit_entity.g.dart';

@JsonSerializable()
class WardrobeOutfitEntity {
  final int id;
  final String name;
  final List<WardrobeItemEntity>? items;
  @JsonKey(name: 'wearsCount', defaultValue: 0)
  final int numberOfWears;
  final String? image;
  final ProfileEntity? user;
  final WardrobeOccasionEntity? occasion;
  // final Map<String, dynamic>? occasion;

  WardrobeOutfitEntity({
    required this.id,
    required this.name,
    this.items,
    this.numberOfWears = 0,
    this.image,
    this.user,
    this.occasion,
  });

  factory WardrobeOutfitEntity.fromJson(Map<String, dynamic> json) => _$WardrobeOutfitEntityFromJson(json);
  Map<String, dynamic> toJson() => _$WardrobeOutfitEntityToJson(this);
}