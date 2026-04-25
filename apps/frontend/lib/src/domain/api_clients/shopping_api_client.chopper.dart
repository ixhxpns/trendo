// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

part of 'shopping_api_client.dart';

// **************************************************************************
// ChopperGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _$ShoppingApiClient extends ShoppingApiClient {
  _$ShoppingApiClient([ChopperClient? client]) {
    if (client == null) return;
    this.client = client;
  }

  @override
  final Type definitionType = ShoppingApiClient;

  @override
  Future<Response<ApiResponseDto>> getProducts(
    Map<String, dynamic> query, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/shopping/products');
    final Map<String, dynamic> $params = query;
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
  Future<Response<ApiResponseDto>> getFavourites({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/wishlist/products');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> addToFavourites(
    Map<String, dynamic> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/wishlist/add');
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
  Future<Response<ApiResponseDto>> removeFavourite(
    int id, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/wishlist/${id}');
    final Request $request = Request('DELETE', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }
}
