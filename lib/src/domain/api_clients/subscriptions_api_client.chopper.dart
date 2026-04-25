// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

part of 'subscriptions_api_client.dart';

// **************************************************************************
// ChopperGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _$SubscriptionsApiClient extends SubscriptionsApiClient {
  _$SubscriptionsApiClient([ChopperClient? client]) {
    if (client == null) return;
    this.client = client;
  }

  @override
  final Type definitionType = SubscriptionsApiClient;

  @override
  Future<Response<ApiResponseDto>> setSubscription(
    Map<String, dynamic> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/subscription');
    final $body = body;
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
  Future<Response<ApiResponseDto>> updateSubscription(
    int id,
    Map<String, dynamic> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/subscription/${id}');
    final $body = body;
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
  Future<Response<ApiResponseDto>> validateAppleSubscription(
    Map<String, dynamic> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/subscription/apple-check');
    final $body = body;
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
  Future<Response<ApiResponseDto>> validateGoogleSubscription(
    Map<String, dynamic> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/subscription/google-check');
    final $body = body;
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
  Future<Response<ApiResponseDto>> getSubscription(
    String type, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/shopping/products/${type}');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }
}
