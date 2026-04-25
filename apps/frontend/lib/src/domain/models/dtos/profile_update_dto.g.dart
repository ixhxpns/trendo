// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_update_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileUpdateDto _$ProfileUpdateDtoFromJson(Map<String, dynamic> json) =>
    ProfileUpdateDto(
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      username: json['username'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      height: json['height'] as String?,
      language: json['language'] as String?,
      currency: json['currency'] as String?,
      bodyShape: json['bodyShape'] as String?,
      gender: json['gender'] as String?,
      styleGoal: json['styleGoal'] as String?,
      birthday: json['birthDate'] as String?,
      profileImage: json['profileImage'] as String?,
      bodyMeasurement: json['bodyMeasurement'] as String?,
      hairColor: json['hairColor'] as String?,
      skinColor: json['skinColor'] as String?,
      eyeColor: json['eyeColor'] as String?,
      lifestyle: (json['lifestyle'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      cultural: json['cultural'] as String?,
      fullHeightPhoto: json['fullHeightPhoto'] as String?,
    );

Map<String, dynamic> _$ProfileUpdateDtoToJson(ProfileUpdateDto instance) =>
    <String, dynamic>{
      'firstName': ?instance.firstName,
      'lastName': ?instance.lastName,
      'username': ?instance.username,
      'email': ?instance.email,
      'phone': ?instance.phone,
      'height': ?instance.height,
      'language': ?instance.language,
      'currency': ?instance.currency,
      'bodyShape': ?instance.bodyShape,
      'gender': ?instance.gender,
      'styleGoal': ?instance.styleGoal,
      'birthDate': ?instance.birthday,
      'profileImage': ?instance.profileImage,
      'bodyMeasurement': ?instance.bodyMeasurement,
      'eyeColor': ?instance.eyeColor,
      'skinColor': ?instance.skinColor,
      'hairColor': ?instance.hairColor,
      'lifestyle': ?instance.lifestyle,
      'cultural': ?instance.cultural,
      'fullHeightPhoto': ?instance.fullHeightPhoto,
    };
