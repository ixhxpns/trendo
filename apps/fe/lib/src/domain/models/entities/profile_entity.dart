import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/domain/models/entities/app_subscription_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';

part 'profile_entity.g.dart';

@JsonSerializable()
class ProfileEntity {
  final int id;
  final String firstName;
  final String? lastName;
  final String createdAt;
  final String updatedAt;
  final String? username;
  final String? height;
  final String email;
  final String? phone;
  final String? language;
  final String? currency;
  final bool verified;
  final String signupProvider;
  final bool efaEnabled;
  final String? bodyShape;
  final String gender;
  final String? styleGoal;
  @JsonKey(name: 'birthDate')
  final String? birthday;
  @JsonKey(name: 'profileImage')
  final String? avatar;
  final String? bodyMeasurement;
  final AppSubscriptionEntity? subscription;
  final bool isChild;
  final List<ProfilePreferencesEntity?>? styles;
  final List<ProfilePreferencesEntity?>? aesthetics;
  final List<ProfilePreferencesEntity?>? colors;
  final List<ProfilePreferencesEntity?>? expectations;
  final List<ProfilePreferencesEntity?>? patterns;
  final List<ProfilePreferencesEntity?>? occasions;
  final List<ProfilePreferencesEntity?>? brands;
  final List<ProfilePreferencesEntity?>? childThemes;
  final String? eyeColor;
  final String? skinColor;
  final String? hairColor;
  final String? cultural;
  final String? lifestyle;
  final String? fullHeightPhoto;

  const ProfileEntity({
    required this.id,
    required this.firstName,
    this.lastName,
    required this.createdAt,
    required this.updatedAt,
    this.username,
    required this.email,
    this.height,
    this.phone,
    this.language,
    this.currency,
    this.subscription,
    this.isChild = false,
    required this.verified,
    required this.signupProvider,
    required this.efaEnabled,
    required this.bodyShape,
    required this.gender,
    this.styleGoal,
    this.birthday,
    this.avatar,
    this.bodyMeasurement,
    this.hairColor,
    this.skinColor,
    this.eyeColor,
    this.styles,
    this.aesthetics,
    this.colors,
    this.expectations,
    this.patterns,
    this.occasions,
    this.brands,
    this.childThemes,
    this.cultural,
    this.lifestyle,
    this.fullHeightPhoto,
  }): super();

  int get heightNum {
    if (height == null) return 0;
    return int.tryParse(height!.replaceAll('cm', '').trim()) ?? 0;
  }

  factory ProfileEntity.fromJson(Map<String, dynamic> json) => _$ProfileEntityFromJson(json);
  Map<String, dynamic> toJson() => _$ProfileEntityToJson(this);
}