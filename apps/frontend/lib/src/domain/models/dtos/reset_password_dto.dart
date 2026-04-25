import 'package:json_annotation/json_annotation.dart';

part 'reset_password_dto.g.dart';

@JsonSerializable()
class ResetPasswordDto {
  final String? email;
  final String? code;
  final String? password;
  final String? confirmPassword;

  const ResetPasswordDto({
    this.email,
    this.code,
    this.password,
    this.confirmPassword,
  });

  ResetPasswordDto copyWith({
    String? email,
    String? code,
    String? password,
    String? confirmPassword,
}) {
    return ResetPasswordDto(
      email: email ?? this.email,
      code: code ?? this.code,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
    );
  }

  factory ResetPasswordDto.fromJson(Map<String, dynamic> json) => _$ResetPasswordDtoFromJson(json);
  Map<String, dynamic> toJson() => _$ResetPasswordDtoToJson(this);
}