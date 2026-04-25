// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sign_in_apple_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SignInAppleDto _$SignInAppleDtoFromJson(Map<String, dynamic> json) =>
    SignInAppleDto(
      code: json['code'] as String,
      email: json['email'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
    );

Map<String, dynamic> _$SignInAppleDtoToJson(SignInAppleDto instance) =>
    <String, dynamic>{
      'code': instance.code,
      'email': ?instance.email,
      'firstName': ?instance.firstName,
      'lastName': ?instance.lastName,
    };
