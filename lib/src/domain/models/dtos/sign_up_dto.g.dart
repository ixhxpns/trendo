// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sign_up_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SignUpDto _$SignUpDtoFromJson(Map<String, dynamic> json) => SignUpDto(
  firstName: json['firstName'] as String,
  lastName: json['lastName'] as String,
  height: json['height'] as String,
  email: json['email'] as String,
  gender: json['gender'] as String,
  password: json['password'] as String,
  confirmPassword: json['confirmPassword'] as String,
  acceptedTermsAndConditions:
      json['acceptedTermsAndConditions'] as bool? ?? true,
);

Map<String, dynamic> _$SignUpDtoToJson(SignUpDto instance) => <String, dynamic>{
  'firstName': instance.firstName,
  'lastName': instance.lastName,
  'height': instance.height,
  'email': instance.email,
  'gender': instance.gender,
  'password': instance.password,
  'confirmPassword': instance.confirmPassword,
  'acceptedTermsAndConditions': instance.acceptedTermsAndConditions,
};
