// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

part of 'profile_api_client.dart';

// **************************************************************************
// ChopperGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _$ProfileApiClient extends ProfileApiClient {
  _$ProfileApiClient([ChopperClient? client]) {
    if (client == null) return;
    this.client = client;
  }

  @override
  final Type definitionType = ProfileApiClient;

  @override
  Future<Response<ApiResponseDto>> get({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/profile/me');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> update(
    List<PartValue<dynamic>> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/profile/update');
    final Map<String, String> $headers = {
      'Content-Type': 'multipart/form-data',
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
  Future<Response<ApiResponseDto>> delete({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/profile/me');
    final Request $request = Request('DELETE', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> changePassword(
    Map<String, dynamic> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/profile/change-password');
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
  Future<Response<ApiResponseDto>> getWeatherForecast(
    Map<String, dynamic> params, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/weather/forecast');
    final Map<String, dynamic> $params = params;
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
      tag: tag,
    );
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> getCalendarOutfits(
    int date, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/calendar');
    final Map<String, dynamic> $params = <String, dynamic>{'dateFilter': date};
    final Request $request = Request(
      'GET',
      $url,
      client.baseUrl,
      parameters: $params,
      tag: tag,
    );
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> addOutfitToCalendar(
    Map<String, dynamic> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/calendar');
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
  Future<Response<ApiResponseDto>> deleteOutfitFromCalendar(
    int id, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/calendar/${id}');
    final Request $request = Request('DELETE', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> getAllStatistics({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/statistics/all');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> getAllChildren({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/child');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> createChild(
    Map<String, dynamic> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/child');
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
  Future<Response<ApiResponseDto>> updateChild(
    int id,
    Map<String, dynamic> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/child/${id}');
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
  Future<Response<ApiResponseDto>> signInAsChild(
    int id, {
    ApiClientTagEntity tag = const ApiClientTagEntity(
      errorHandling: ApiClientErrorHandling.manual,
      tokenType: ApiClientTokenType.parent,
    ),
  }) {
    final Uri $url = Uri.parse('child/${id}/login');
    final Request $request = Request('POST', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> uploadImageToServer(
    MultipartFile? image, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/profile/common-upload-image');
    final Map<String, String> $headers = {
      'Content-Type': 'multipart/form-data',
    };
    final List<PartValue> $parts = <PartValue>[
      PartValueFile<MultipartFile?>('image', image),
    ];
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
