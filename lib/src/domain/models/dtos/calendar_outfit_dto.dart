import 'package:json_annotation/json_annotation.dart';

part 'calendar_outfit_dto.g.dart';

@JsonSerializable()
class CalendarOutfitDto {
  final int? outfitId;
  final int? occasionId;
  final int? wearAt;

  CalendarOutfitDto({
    this.outfitId,
    this.occasionId,
    this.wearAt,
  });

  CalendarOutfitDto copyWith({
    int? outfitId,
    int? occasionId,
    int? wearAt,
  }) {
    return CalendarOutfitDto(
      outfitId: outfitId ?? this.outfitId,
      occasionId: occasionId ?? this.occasionId,
      wearAt: wearAt ?? this.wearAt,
    );
  }

  factory CalendarOutfitDto.fromJson(Map<String, dynamic> json) => _$CalendarOutfitDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CalendarOutfitDtoToJson(this);
}
