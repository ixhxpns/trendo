// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileEntity _$ProfileEntityFromJson(Map<String, dynamic> json) =>
    ProfileEntity(
      id: (json['id'] as num).toInt(),
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String?,
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
      username: json['username'] as String?,
      email: json['email'] as String,
      height: json['height'] as String?,
      phone: json['phone'] as String?,
      language: json['language'] as String?,
      currency: json['currency'] as String?,
      subscription: json['subscription'] == null
          ? null
          : AppSubscriptionEntity.fromJson(
              json['subscription'] as Map<String, dynamic>,
            ),
      isChild: json['isChild'] as bool? ?? false,
      verified: json['verified'] as bool,
      signupProvider: json['signupProvider'] as String,
      efaEnabled: json['efaEnabled'] as bool,
      bodyShape: json['bodyShape'] as String?,
      gender: json['gender'] as String,
      styleGoal: json['styleGoal'] as String?,
      birthday: json['birthDate'] as String?,
      avatar: json['profileImage'] as String?,
      bodyMeasurement: json['bodyMeasurement'] as String?,
      hairColor: json['hairColor'] as String?,
      skinColor: json['skinColor'] as String?,
      eyeColor: json['eyeColor'] as String?,
      styles: (json['styles'] as List<dynamic>?)
          ?.map(
            (e) => e == null
                ? null
                : ProfilePreferencesEntity.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      aesthetics: (json['aesthetics'] as List<dynamic>?)
          ?.map(
            (e) => e == null
                ? null
                : ProfilePreferencesEntity.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      colors: (json['colors'] as List<dynamic>?)
          ?.map(
            (e) => e == null
                ? null
                : ProfilePreferencesEntity.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      expectations: (json['expectations'] as List<dynamic>?)
          ?.map(
            (e) => e == null
                ? null
                : ProfilePreferencesEntity.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      patterns: (json['patterns'] as List<dynamic>?)
          ?.map(
            (e) => e == null
                ? null
                : ProfilePreferencesEntity.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      occasions: (json['occasions'] as List<dynamic>?)
          ?.map(
            (e) => e == null
                ? null
                : ProfilePreferencesEntity.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      brands: (json['brands'] as List<dynamic>?)
          ?.map(
            (e) => e == null
                ? null
                : ProfilePreferencesEntity.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      childThemes: (json['childThemes'] as List<dynamic>?)
          ?.map(
            (e) => e == null
                ? null
                : ProfilePreferencesEntity.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      cultural: json['cultural'] as String?,
      lifestyle: json['lifestyle'] as String?,
      fullHeightPhoto: json['fullHeightPhoto'] as String?,
    );

Map<String, dynamic> _$ProfileEntityToJson(ProfileEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
      'username': instance.username,
      'height': instance.height,
      'email': instance.email,
      'phone': instance.phone,
      'language': instance.language,
      'currency': instance.currency,
      'verified': instance.verified,
      'signupProvider': instance.signupProvider,
      'efaEnabled': instance.efaEnabled,
      'bodyShape': instance.bodyShape,
      'gender': instance.gender,
      'styleGoal': instance.styleGoal,
      'birthDate': instance.birthday,
      'profileImage': instance.avatar,
      'bodyMeasurement': instance.bodyMeasurement,
      'subscription': instance.subscription,
      'isChild': instance.isChild,
      'styles': instance.styles,
      'aesthetics': instance.aesthetics,
      'colors': instance.colors,
      'expectations': instance.expectations,
      'patterns': instance.patterns,
      'occasions': instance.occasions,
      'brands': instance.brands,
      'childThemes': instance.childThemes,
      'eyeColor': instance.eyeColor,
      'skinColor': instance.skinColor,
      'hairColor': instance.hairColor,
      'cultural': instance.cultural,
      'lifestyle': instance.lifestyle,
      'fullHeightPhoto': instance.fullHeightPhoto,
    };
