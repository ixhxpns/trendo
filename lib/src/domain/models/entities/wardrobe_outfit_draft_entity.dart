import 'package:json_annotation/json_annotation.dart';

part 'wardrobe_outfit_draft_entity.g.dart';

@JsonSerializable()
class WardrobeOutfitDraftEntity {
  int occasionId;
  List<int> items;
  String? image;
  int? outfitId;

  WardrobeOutfitDraftEntity({
    required this.occasionId,
    this.items = const [],
    this.image,
    this.outfitId,
  });

  factory WardrobeOutfitDraftEntity.fromJson(Map<String, dynamic> json) => _$WardrobeOutfitDraftEntityFromJson(json);
  Map<String, dynamic> toJson() => _$WardrobeOutfitDraftEntityToJson(this);
}