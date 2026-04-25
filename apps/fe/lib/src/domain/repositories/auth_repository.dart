import 'dart:async';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:trendo/src/constants/storage_keys.dart';
import 'package:trendo/src/domain/api_clients/auth_api_client.dart';
import 'package:trendo/src/domain/models/dtos/reset_password_dto.dart';
import 'package:trendo/src/domain/models/dtos/sign_in_apple_dto.dart';
import 'package:trendo/src/domain/models/dtos/sign_in_dto.dart';
import 'package:trendo/src/domain/models/dtos/sign_up_dto.dart';
import 'package:trendo/src/domain/models/dtos/auth_token_dto.dart';
import 'package:trendo/src/domain/models/exceptions/custom_http_exception.dart';
import 'package:trendo/src/domain/services/storage_service.dart';
import 'package:trendo/src/enums/api_client_tag_enum.dart';
import 'package:trendo/src/localizations/app_localisation_singleton.dart';

final class AuthRepository {
  AuthRepository({
    required AuthApiClient authApiClient,
    required AppStorageService appStorageService,
  })  : _authApiClient = authApiClient,
        _appStorageService = appStorageService;

  final AuthApiClient _authApiClient;
  final AppStorageService _appStorageService;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'https://www.googleapis.com/auth/userinfo.profile']);

  Future<String?> getAccessToken({ApiClientTokenType tokenType = ApiClientTokenType.auto}) async {
    switch (tokenType) {
      case ApiClientTokenType.auto:
        final childId = await _appStorageService.getData<int>(AppStorageKeys.selectedChildId);
        return await _appStorageService.getSecureData(childId != null ? AppStorageKeys.childAccessToken : AppStorageKeys.accessToken);
      case ApiClientTokenType.child:
        return await _appStorageService.getSecureData(AppStorageKeys.childAccessToken);
      case ApiClientTokenType.parent:
        return await _appStorageService.getSecureData(AppStorageKeys.accessToken);
    }
  }

  void clearTokenStorage() {
    _appStorageService.removeSecureData(AppStorageKeys.accessToken);
    _appStorageService.removeSecureData(AppStorageKeys.refreshToken);
    _appStorageService.removeSecureData(AppStorageKeys.childAccessToken);
    _appStorageService.removeSecureData(AppStorageKeys.childRefreshToken);
  }

  Future<void> _saveTokensToStorage(AuthTokenDto tokens) async {
    await _appStorageService.setSecureData(AppStorageKeys.accessToken, tokens.accessToken);
    await _appStorageService.setSecureData(AppStorageKeys.refreshToken, tokens.refreshToken);
    await _appStorageService.removeData(AppStorageKeys.selectedChildId);
  }

  Future<void> signIn(SignInDto data) async {
    final result = await _authApiClient.signIn(data.toJson());
    if (result.body != null) {
      final AuthTokenDto tokens = AuthTokenDto.fromJson(result.body!.data);
      await _saveTokensToStorage(tokens);
    } else {
      throw CustomHttpException(result.error);
    }
  }

  Future<void> signUp(SignUpDto data) async {
    final result = await _authApiClient.signUp(data.toJson());
    if (result.body != null) {
      final AuthTokenDto tokens = AuthTokenDto.fromJson(result.body!.data);
      await _saveTokensToStorage(tokens);
    } else {
      throw CustomHttpException(result.error);
    }
  }

  Future<bool?> signInWithGoogle() async {
    final credential = await _googleSignIn.signIn();
    if (credential != null) {
      final result = await _authApiClient.signInWithGoogle({'code': credential.serverAuthCode});
      if (result.body != null) {
        final AuthTokenDto tokens = AuthTokenDto.fromJson(result.body!.data);
        await _saveTokensToStorage(tokens);
        return tokens.isNewUser;
      } else {
        throw CustomHttpException(result.error);
      }
    } else {
      throw CustomHttpException(AppLocalisationSingleton.l10n?.googleSignInCancelled);
    }
  }

  Future<void> signOutGoogle() async {
    if (await _googleSignIn.isSignedIn()) {
      await _googleSignIn.signOut();
    }
  }

  Future<bool?> signInWithApple() async {
    final credential = await SignInWithApple.getAppleIDCredential(scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName]);
    final String name = credential.givenName ?? 'user${DateTime.now().millisecondsSinceEpoch}';
    final payload = SignInAppleDto(code: credential.authorizationCode, email: credential.email, firstName: name, lastName: credential.familyName);
    final result = await _authApiClient.signInWithApple(payload.toJson());
    if (result.body != null) {
      final AuthTokenDto tokens = AuthTokenDto.fromJson(result.body!.data);
      await _saveTokensToStorage(tokens);
      return tokens.isNewUser;
    } else {
      throw CustomHttpException(result.error);
    }
  }

  Future<String> refreshAccessToken() async {
    final childId = await _appStorageService.getData<int>(AppStorageKeys.selectedChildId);
    final bool isChild = childId != null;
    final String? refreshToken = await _appStorageService.getSecureData(isChild ? AppStorageKeys.childRefreshToken : AppStorageKeys.refreshToken);
    if (refreshToken != null) {
      final result = await _authApiClient.refreshToken({'refreshToken': refreshToken});
      if (result.body != null) {
        final String accessToken = result.body!.data['accessToken'];
        await _appStorageService.setSecureData(isChild ? AppStorageKeys.childAccessToken : AppStorageKeys.accessToken, accessToken);
        await _appStorageService.removeSecureData(isChild ? AppStorageKeys.childRefreshToken : AppStorageKeys.refreshToken);
        return accessToken;
      }
    }
    clearTokenStorage();
    throw CustomHttpException(AppLocalisationSingleton.l10n?.yourSessionIsExpired);
  }

  Future<void> forgotPassword(String email) async {
    final result = await _authApiClient.forgotPassword({'email': email});
    if (result.error != null) {
      throw CustomHttpException(result.error);
    }
  }

  Future<void> resetPassword(ResetPasswordDto payload) async {
    final result = await _authApiClient.resetPassword(payload.toJson());
    if (result.error != null) {
      throw CustomHttpException(result.error);
    }
  }

  Future<bool> isResetPasswordCodeValid(String code) async {
    final result = await _authApiClient.checkResetPasswordCode(code);
    if (result.body!.data == null) {
      throw Exception();
    }
    return true;
  }
}
