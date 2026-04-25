import 'package:json_annotation/json_annotation.dart';

part 'wardrobe_new_outfit_dto.g.dart';

@JsonSerializable()
class WardrobeNewOutfitDto {
  final String name;
  List<int> itemIds;
  final int occasionId;
  final String? image;

  WardrobeNewOutfitDto({
    required this.name,
    required this.itemIds,
    required this.occasionId,
    this.image,
  });

  factory WardrobeNewOutfitDto.fromJson(Map<String, dynamic> json) => _$WardrobeNewOutfitDtoFromJson(json);
  Map<String, dynamic> toJson() => _$WardrobeNewOutfitDtoToJson(this);
}
