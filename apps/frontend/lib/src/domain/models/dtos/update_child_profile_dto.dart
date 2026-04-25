import 'package:json_annotation/json_annotation.dart';

part 'update_child_profile_dto.g.dart';

@JsonSerializable(includeIfNull: false)
class UpdateChildProfileDto {
  final String? firstName;
  final String? gender;
  final int? age;
  final String? eyeColor;
  final String? skinColor;
  final String? hairColor;

  const UpdateChildProfileDto({
    this.firstName,
    this.gender,
    this.age,
    this.eyeColor,
    this.skinColor,
    this.hairColor,
  });

  factory UpdateChildProfileDto.fromJson(json) => _$UpdateChildProfileDtoFromJson(json);
  Map<String, dynamic> toJson() => _$UpdateChildProfileDtoToJson(this);
}
