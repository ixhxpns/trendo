import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';

part 'profile_preferences_color_type_entity.g.dart';

@JsonSerializable()
class ProfilePreferencesColorTypeEntity {
  List<ProfilePreferencesEntity> eyes;
  @JsonKey(name: 'skins')
  List<ProfilePreferencesEntity> skin;
  @JsonKey(name: 'hairs')
  List<ProfilePreferencesEntity> hair;

  ProfilePreferencesColorTypeEntity({
    required this.eyes,
    required this.skin,
    required this.hair,
  });

  factory ProfilePreferencesColorTypeEntity.fromJson(json) => _$ProfilePreferencesColorTypeEntityFromJson(json);
  Map<String, dynamic> toJson() => _$ProfilePreferencesColorTypeEntityToJson(this);
}
