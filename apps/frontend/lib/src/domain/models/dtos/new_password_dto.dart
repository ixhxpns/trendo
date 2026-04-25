import 'package:json_annotation/json_annotation.dart';

part 'new_password_dto.g.dart';

@JsonSerializable()
class NewPasswordDto {
  final String oldPassword;
  final String newPassword;
  final String confirmPassword;

  const NewPasswordDto({
    required this.oldPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  factory NewPasswordDto.fromJson(Map<String, dynamic> json) => _$NewPasswordDtoFromJson(json);
  Map<String, dynamic> toJson() => _$NewPasswordDtoToJson(this);
}
