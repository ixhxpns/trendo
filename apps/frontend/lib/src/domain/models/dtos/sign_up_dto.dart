import 'package:json_annotation/json_annotation.dart';

part 'sign_up_dto.g.dart';

@JsonSerializable()
class SignUpDto {
  final String firstName;
  final String lastName;
  final String height;
  final String email;
  final String gender;
  final String password;
  final String confirmPassword;
  final bool acceptedTermsAndConditions;

  SignUpDto({
    required this.firstName,
    required this.lastName,
    required String height,
    required this.email,
    required this.gender,
    required this.password,
    required this.confirmPassword,
    this.acceptedTermsAndConditions = true,
  }): height = '$height cm';

  factory SignUpDto.fromJsom(Map<String, dynamic> json) => _$SignUpDtoFromJson(json);
  Map<String, dynamic> toJson() => _$SignUpDtoToJson(this);
}
