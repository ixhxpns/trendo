import 'package:json_annotation/json_annotation.dart';

part 'sign_in_apple_dto.g.dart';

@JsonSerializable(includeIfNull: false)
class SignInAppleDto {
  final String code;
  final String? email;
  final String? firstName;
  final String? lastName;

  const SignInAppleDto({
    required this.code,
    this.email,
    this.firstName,
    this.lastName,
  });

  factory SignInAppleDto.fromJson(Map<String, dynamic> json) => _$SignInAppleDtoFromJson(json);
  Map<String, dynamic> toJson() => _$SignInAppleDtoToJson(this);
}