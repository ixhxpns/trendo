// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'new_password_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NewPasswordDto _$NewPasswordDtoFromJson(Map<String, dynamic> json) =>
    NewPasswordDto(
      oldPassword: json['oldPassword'] as String,
      newPassword: json['newPassword'] as String,
      confirmPassword: json['confirmPassword'] as String,
    );

Map<String, dynamic> _$NewPasswordDtoToJson(NewPasswordDto instance) =>
    <String, dynamic>{
      'oldPassword': instance.oldPassword,
      'newPassword': instance.newPassword,
      'confirmPassword': instance.confirmPassword,
    };
