import 'package:equatable/equatable.dart';
import 'package:trendo/src/domain/models/dtos/reset_password_dto.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';

class AuthState extends Equatable {
  const AuthState({
    this.appAuthStatus = AuthStatus.initial,
    this.loginStatus = AuthStatus.initial,
    this.registrationStatus = AuthStatus.initial,
    this.socialAuthStatus = AuthStatus.initial,
    this.isNewSocialUser = false,
    this.resetPasswordEmailStatus = GeneralStatus.initial,
    this.resetPasswordCodeStatus = GeneralStatus.initial,
    this.resetPasswordStatus = GeneralStatus.initial,
    this.resetPasswordDto,
  });

  final AuthStatus appAuthStatus;
  final AuthStatus loginStatus;
  final AuthStatus registrationStatus;
  final AuthStatus socialAuthStatus;
  final bool isNewSocialUser;
  final GeneralStatus resetPasswordEmailStatus;
  final GeneralStatus resetPasswordCodeStatus;
  final GeneralStatus resetPasswordStatus;
  final ResetPasswordDto? resetPasswordDto;

  AuthState copyWith({
    AuthStatus? appAuthStatus,
    AuthStatus? loginStatus,
    AuthStatus? registrationStatus,
    AuthStatus? socialAuthStatus,
    bool? isNewSocialUser,
    GeneralStatus? resetPasswordEmailStatus,
    GeneralStatus? resetPasswordCodeStatus,
    GeneralStatus? resetPasswordStatus,
    ResetPasswordDto? Function()? resetPasswordDto,
  }) {
    return AuthState(
      appAuthStatus: appAuthStatus ?? this.appAuthStatus,
      loginStatus: loginStatus ?? this.loginStatus,
      registrationStatus: registrationStatus ?? this.registrationStatus,
      socialAuthStatus: socialAuthStatus ?? this.socialAuthStatus,
      isNewSocialUser: isNewSocialUser ?? this.isNewSocialUser,
      resetPasswordEmailStatus: resetPasswordEmailStatus ?? this.resetPasswordEmailStatus,
      resetPasswordCodeStatus: resetPasswordCodeStatus ?? this.resetPasswordCodeStatus,
      resetPasswordStatus: resetPasswordStatus ?? this.resetPasswordStatus,
      resetPasswordDto: resetPasswordDto != null ? resetPasswordDto() : this.resetPasswordDto,
    );
  }

  @override
  List<Object?> get props => [
        appAuthStatus,
        loginStatus,
        registrationStatus,
        socialAuthStatus,
        isNewSocialUser,
        resetPasswordEmailStatus,
        resetPasswordCodeStatus,
        resetPasswordStatus,
        resetPasswordDto,
      ];
}
