// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

part of 'auth_api_client.dart';

// **************************************************************************
// ChopperGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _$AuthApiClient extends AuthApiClient {
  _$AuthApiClient([ChopperClient? client]) {
    if (client == null) return;
    this.client = client;
  }

  @override
  final Type definitionType = AuthApiClient;

  @override
  Future<Response<ApiResponseDto>> signIn(
    Map<String, dynamic> data, {
    ApiClientTagEntity tag = const ApiClientTagEntity(
      errorHandling: ApiClientErrorHandling.manual,
    ),
  }) {
    final Uri $url = Uri.parse('/auth/login');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
      tag: tag,
    );
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> signUp(
    Map<String, dynamic> data, {
    ApiClientTagEntity tag = const ApiClientTagEntity(
      errorHandling: ApiClientErrorHandling.manual,
    ),
  }) {
    final Uri $url = Uri.parse('/auth/signup');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
      tag: tag,
    );
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> signInWithGoogle(
    Map<String, dynamic> data, {
    ApiClientTagEntity tag = const ApiClientTagEntity(
      errorHandling: ApiClientErrorHandling.manual,
    ),
  }) {
    final Uri $url = Uri.parse('/auth/google');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
      tag: tag,
    );
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> signInWithApple(
    Map<String, dynamic> data, {
    ApiClientTagEntity tag = const ApiClientTagEntity(
      errorHandling: ApiClientErrorHandling.manual,
    ),
  }) {
    final Uri $url = Uri.parse('/auth/apple');
    final $body = data;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
      tag: tag,
    );
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> refreshToken(
    Map<String, dynamic> token, {
    ApiClientTagEntity tag = const ApiClientTagEntity(
      errorHandling: ApiClientErrorHandling.manual,
    ),
  }) {
    final Uri $url = Uri.parse('/auth/refresh');
    final $body = token;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
      tag: tag,
    );
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> forgotPassword(
    Map<String, dynamic> emailPayload, {
    ApiClientTagEntity tag = const ApiClientTagEntity(
      errorHandling: ApiClientErrorHandling.manual,
    ),
  }) {
    final Uri $url = Uri.parse('/auth/forgot');
    final $body = emailPayload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
      tag: tag,
    );
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> resetPassword(
    Map<String, dynamic> payload, {
    ApiClientTagEntity tag = const ApiClientTagEntity(
      errorHandling: ApiClientErrorHandling.manual,
    ),
  }) {
    final Uri $url = Uri.parse('/code/reset');
    final $body = payload;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      body: $body,
      tag: tag,
    );
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> checkResetPasswordCode(
    String code, {
    ApiClientTagEntity tag = const ApiClientTagEntity(
      errorHandling: ApiClientErrorHandling.manual,
    ),
  }) {
    final Uri $url = Uri.parse('/code/check/reset/${code}');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }
}
