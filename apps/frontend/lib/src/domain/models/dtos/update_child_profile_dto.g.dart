// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_child_profile_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateChildProfileDto _$UpdateChildProfileDtoFromJson(
  Map<String, dynamic> json,
) => UpdateChildProfileDto(
  firstName: json['firstName'] as String?,
  gender: json['gender'] as String?,
  age: (json['age'] as num?)?.toInt(),
  eyeColor: json['eyeColor'] as String?,
  skinColor: json['skinColor'] as String?,
  hairColor: json['hairColor'] as String?,
);

Map<String, dynamic> _$UpdateChildProfileDtoToJson(
  UpdateChildProfileDto instance,
) => <String, dynamic>{
  'firstName': ?instance.firstName,
  'gender': ?instance.gender,
  'age': ?instance.age,
  'eyeColor': ?instance.eyeColor,
  'skinColor': ?instance.skinColor,
  'hairColor': ?instance.hairColor,
};
