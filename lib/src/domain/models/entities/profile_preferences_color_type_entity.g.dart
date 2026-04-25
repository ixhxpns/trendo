// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_preferences_color_type_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfilePreferencesColorTypeEntity _$ProfilePreferencesColorTypeEntityFromJson(
  Map<String, dynamic> json,
) => ProfilePreferencesColorTypeEntity(
  eyes: (json['eyes'] as List<dynamic>)
      .map((e) => ProfilePreferencesEntity.fromJson(e as Map<String, dynamic>))
      .toList(),
  skin: (json['skins'] as List<dynamic>)
      .map((e) => ProfilePreferencesEntity.fromJson(e as Map<String, dynamic>))
      .toList(),
  hair: (json['hairs'] as List<dynamic>)
      .map((e) => ProfilePreferencesEntity.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ProfilePreferencesColorTypeEntityToJson(
  ProfilePreferencesColorTypeEntity instance,
) => <String, dynamic>{
  'eyes': instance.eyes,
  'skins': instance.skin,
  'hairs': instance.hair,
};
