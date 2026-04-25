// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

part of 'non_auth_ai_stylist_api_client.dart';

// **************************************************************************
// ChopperGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _$NonAuthAiStylistApiClient extends NonAuthAiStylistApiClient {
  _$NonAuthAiStylistApiClient([ChopperClient? client]) {
    if (client == null) return;
    this.client = client;
  }

  @override
  final Type definitionType = NonAuthAiStylistApiClient;

  @override
  Future<Response<ApiResponseDto>> nonAuthAiStylistCheck(
    int occasionId,
    List<PartValue<dynamic>> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse(
      '/outfit-check/non-auth-recommendation/${occasionId}',
    );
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
}
