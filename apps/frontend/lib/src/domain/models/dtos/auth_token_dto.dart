import 'package:json_annotation/json_annotation.dart';

part 'auth_token_dto.g.dart';

@JsonSerializable(includeIfNull: false)
class AuthTokenDto {
  final String accessToken;
  final String refreshToken;
  final bool? isNewUser;

  const AuthTokenDto({required this.accessToken, required this.refreshToken, this.isNewUser});

  factory AuthTokenDto.fromJson(json) => _$AuthTokenDtoFromJson(json);
  Map<String, dynamic> toJson() => _$AuthTokenDtoToJson(this);
}