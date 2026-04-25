import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/auth/auth_state.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/domain/models/dtos/reset_password_dto.dart';
import 'package:trendo/src/domain/models/dtos/sign_in_dto.dart';
import 'package:trendo/src/domain/models/dtos/sign_up_dto.dart';
import 'package:trendo/src/domain/models/exceptions/custom_http_exception.dart';
import 'package:trendo/src/domain/repositories/auth_repository.dart';
import 'package:trendo/src/domain/services/logger_service.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/domain/interfaces/reset_state_interface.dart';

final class AuthCubit extends Cubit<AuthState> implements ResetStateInterface {
  AuthCubit({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthState());

  final AuthRepository _authRepository;
  final LoggerService _logger = LoggerService(name: 'Auth Cubit');

  @override
  void resetState({bool clearStorage = true}) {
    if (clearStorage) {
      _authRepository.clearTokenStorage();
    }
    _authRepository.signOutGoogle();
    final authState = AuthState().copyWith(appAuthStatus: AuthStatus.unauthenticated);
    emit(authState);
  }

  set appAuthStatus(AuthStatus status) => emit(state.copyWith(appAuthStatus: status));

  Future<void> checkAuthToken() async {
    final String? token = await _authRepository.getAccessToken();
    if (token != null) {
      emit(state.copyWith(appAuthStatus: AuthStatus.authenticated));
    } else {
      emit(state.copyWith(appAuthStatus: AuthStatus.unauthenticated));
    }
  }

  Future<void> login(GlobalKey<FormBuilderState> loginForm) async {
    if (loginForm.currentState != null) {
      if (loginForm.currentState!.saveAndValidate()) {
        emit(state.copyWith(loginStatus: AuthStatus.loading));
        final formData = loginForm.currentState!.value;
        try {
          await _authRepository.signIn(SignInDto(email: formData[SignInFormKeys.email], password: formData[SignInFormKeys.password]));
          emit(state.copyWith(
            loginStatus: AuthStatus.authenticated,
            appAuthStatus: AuthStatus.authenticated,
          ));
        } on CustomHttpException catch (error) {
          OverlayService.showToastNotification(message: error.details, type: ToastificationType.error);
          emit(state.copyWith(loginStatus: AuthStatus.unauthenticated));
        }
      }
    }
  }

  Future<void> signUp(GlobalKey<FormBuilderState> registrationForm) async {
    if (registrationForm.currentState != null) {
      if (registrationForm.currentState!.saveAndValidate()) {
        emit(state.copyWith(registrationStatus: AuthStatus.loading));
        final formValues = registrationForm.currentState!.value;
        try {
          await _authRepository.signUp(
            SignUpDto(
              firstName: formValues[SignUpFormKeys.firstName],
              lastName: formValues[SignUpFormKeys.lastName],
              height: formValues[SignUpFormKeys.height],
              gender: formValues[SignUpFormKeys.gender],
              email: formValues[SignUpFormKeys.email],
              password: formValues[SignUpFormKeys.password],
              confirmPassword: formValues[SignUpFormKeys.password],
            ),
          );
          emit(state.copyWith(
            registrationStatus: AuthStatus.authenticated,
            appAuthStatus: AuthStatus.authenticated,
          ));
        } on CustomHttpException catch (error) {
          OverlayService.showToastNotification(message: error.details, type: ToastificationType.error);
          emit(state.copyWith(registrationStatus: AuthStatus.unauthenticated));
        }
      }
    }
  }

  Future<void> loginWithGoogle(Future<void> Function() getProfile) async {
    try {
      emit(state.copyWith(socialAuthStatus: AuthStatus.loading));
      final isNewUser = await _authRepository.signInWithGoogle();
      // After social login we must get profile data so that the user can update it
      await getProfile();
      emit(state.copyWith(
        socialAuthStatus: AuthStatus.authenticated,
        isNewSocialUser: isNewUser,
        appAuthStatus: AuthStatus.authenticated,
      ));
    } on CustomHttpException catch (error) {
      OverlayService.showToastNotification(message: error.details, type: ToastificationType.error);
      emit(state.copyWith(socialAuthStatus: AuthStatus.unauthenticated));
    } catch (error) {
      _logger.logError(method: 'loginWithGoogle', message: error.toString());
      emit(state.copyWith(socialAuthStatus: AuthStatus.unauthenticated));
    }
  }

  Future<void> loginWithApple(Future<void> Function() getProfile) async {
    try {
      emit(state.copyWith(socialAuthStatus: AuthStatus.loading));
      final isNewUser = await _authRepository.signInWithApple();
      // After social login we must get profile data so that the user can update it
      await getProfile();
      emit(state.copyWith(
        socialAuthStatus: AuthStatus.authenticated,
        isNewSocialUser: isNewUser,
        appAuthStatus: AuthStatus.authenticated,
      ));
    } on CustomHttpException catch (error) {
      OverlayService.showToastNotification(message: error.details, type: ToastificationType.error);
      emit(state.copyWith(socialAuthStatus: AuthStatus.unauthenticated));
    } catch (error) {
      _logger.logError(method: 'loginWithApple', message: error.toString());
      emit(state.copyWith(socialAuthStatus: AuthStatus.unauthenticated));
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      emit(state.copyWith(resetPasswordEmailStatus: GeneralStatus.loading));
      await _authRepository.forgotPassword(email);
      final resetPasswordDto = ResetPasswordDto(email: email);
      emit(state.copyWith(resetPasswordEmailStatus: GeneralStatus.success, resetPasswordDto: () => resetPasswordDto));
    } on CustomHttpException catch (error) {
      OverlayService.showToastNotification(message: error.details, type: ToastificationType.error);
      emit(state.copyWith(resetPasswordEmailStatus: GeneralStatus.error));
    }
  }

  void setResetPasswordDto({String? email, String? code, String? password, String? confirmPassword, bool clear = false}) {
    if (clear) {
      emit(state.copyWith(resetPasswordDto: () => null));
      return;
    }
    final resetPasswordDto = state.resetPasswordDto == null
        ? ResetPasswordDto(
            email: email,
            code: code,
            password: password,
            confirmPassword: confirmPassword,
          )
        : state.resetPasswordDto!.copyWith(
            email: email,
            code: code,
            password: password,
            confirmPassword: confirmPassword,
          );
    emit(state.copyWith(resetPasswordDto: () => resetPasswordDto));
  }

  Future<void> checkResetPasswordCode(String code) async {
    try {
      emit(state.copyWith(resetPasswordCodeStatus: GeneralStatus.loading));
      await _authRepository.isResetPasswordCodeValid(code);
      final resetPasswordDto = state.resetPasswordDto!.copyWith(code: code);
      emit(state.copyWith(resetPasswordCodeStatus: GeneralStatus.success, resetPasswordDto: () => resetPasswordDto));
    } catch (error) {
      _logger.logError(method: 'checkResetPasswordCode', message: error.toString());
      emit(state.copyWith(resetPasswordCodeStatus: GeneralStatus.error));
    }
  }

  Future<void> resetPassword() async {
    try {
      emit(state.copyWith(resetPasswordStatus: GeneralStatus.loading));
      await _authRepository.resetPassword(state.resetPasswordDto!);
      emit(state.copyWith(resetPasswordStatus: GeneralStatus.success));
    } on CustomHttpException catch (error) {
      OverlayService.showToastNotification(message: error.details, type: ToastificationType.error);
      emit(state.copyWith(resetPasswordStatus: GeneralStatus.error));
    }
  }
}
