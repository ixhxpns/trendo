import 'package:json_annotation/json_annotation.dart';

part 'wardrobe_occasion_entity.g.dart';

@JsonSerializable()
class WardrobeOccasionEntity {
  final int id;
  final String name;
  final String description;
  @JsonKey(name: 'imageUrl')
  final String image;

  WardrobeOccasionEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
  });

  factory WardrobeOccasionEntity.fromJson(Map<String, dynamic> json) => _$WardrobeOccasionEntityFromJson(json);
  Map<String, dynamic> toJson() => _$WardrobeOccasionEntityToJson(this);
}
