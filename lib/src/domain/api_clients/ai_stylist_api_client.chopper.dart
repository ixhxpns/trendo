// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

part of 'ai_stylist_api_client.dart';

// **************************************************************************
// ChopperGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _$AiStylistApiClient extends AiStylistApiClient {
  _$AiStylistApiClient([ChopperClient? client]) {
    if (client == null) return;
    this.client = client;
  }

  @override
  final Type definitionType = AiStylistApiClient;

  @override
  Future<Response<ApiResponseDto>> aiStylistCheck(
    int occasionId,
    List<PartValue<dynamic>> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/outfit-check/recommendation/${occasionId}');
    final Map<String, String> $headers = {
      'content-type': 'multipart/form-data',
    };
    final List<PartValue> $parts = body;
    final Request $request = Request(
      'POST',
      $url,
      client.baseUrl,
      parts: $parts,
      multipart: true,
      headers: $headers,
      tag: tag,
    );
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> saveOutfitCheck(
    Map<String, dynamic> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/outfit-check');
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
  Future<Response<ApiResponseDto>> getAllOutfitCheck({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/outfit-check');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> getSpecificOutfitCheck(
    int itemId, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/outfit-check/${itemId}');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> deleteOutfitCheck(
    int itemId, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/outfit-check/${itemId}');
    final Request $request = Request('DELETE', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }
}
