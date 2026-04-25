import 'package:json_annotation/json_annotation.dart';

part 'profile_update_dto.g.dart';

@JsonSerializable(includeIfNull: false)
class ProfileUpdateDto {
  final String? firstName;
  final String? lastName;
  final String? username;
  final String? email;
  final String? phone;
  final String? height;
  final String? language;
  final String? currency;
  final String? bodyShape;
  final String? gender;
  final String? styleGoal;
  @JsonKey(name: 'birthDate')
  final String? birthday;
  @JsonKey(name: 'profileImage')
  final String? profileImage;
  final String? bodyMeasurement;
  final String? eyeColor;
  final String? skinColor;
  final String? hairColor;
  final List<String>? lifestyle;
  final String? cultural;
  final String? fullHeightPhoto;

  const ProfileUpdateDto({
    this.firstName,
    this.lastName,
    this.username,
    this.email,
    this.phone,
    String? height,
    this.language,
    this.currency,
    this.bodyShape,
    this.gender,
    this.styleGoal,
    this.birthday,
    this.profileImage,
    this.bodyMeasurement,
    this.hairColor,
    this.skinColor,
    this.eyeColor,
    this.lifestyle,
    this.cultural,
    this.fullHeightPhoto,
  })  : height = height != null ? '$height cm' : null,
        super();

  factory ProfileUpdateDto.fromJson(json) => _$ProfileUpdateDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileUpdateDtoToJson(this);
}
