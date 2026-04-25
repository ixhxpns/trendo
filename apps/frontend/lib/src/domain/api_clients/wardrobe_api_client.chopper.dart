// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

part of 'wardrobe_api_client.dart';

// **************************************************************************
// ChopperGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _$WardrobeApiClient extends WardrobeApiClient {
  _$WardrobeApiClient([ChopperClient? client]) {
    if (client == null) return;
    this.client = client;
  }

  @override
  final Type definitionType = WardrobeApiClient;

  @override
  Future<Response<ApiResponseDto>> getBasicItems({
    Map<String, dynamic>? queryParams,
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/item/default');
    final Map<String, dynamic> $params = queryParams ?? const {};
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
  Future<Response<ApiResponseDto>> addBasicItemsToProfile(
    Map<String, List<int>> itemIds, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/item/defaultArray');
    final $body = itemIds;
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
  Future<Response<ApiResponseDto>> getProfileItems({
    Map<String, dynamic>? queryParams,
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/item');
    final Map<String, dynamic> $params = queryParams ?? const {};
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
  Future<Response<ApiResponseDto>> getProfileItem(
    int itemId, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/item/${itemId}');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> deleteProfileItem(
    int itemId, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/item/${itemId}');
    final Request $request = Request('DELETE', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> analyzeItemByAI(
    MultipartFile image, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/item/recognition');
    final Map<String, String> $headers = {
      'content-type': 'multipart/form-data',
    };
    final List<PartValue> $parts = <PartValue>[
      PartValueFile<MultipartFile>('image', image),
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

  @override
  Future<Response<ApiResponseDto>> addProfileItem(
    List<PartValue<dynamic>> item, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/item');
    final Map<String, String> $headers = {
      'content-type': 'multipart/form-data',
    };
    final List<PartValue> $parts = item;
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
  Future<Response<ApiResponseDto>> updateProfileItem(
    int itemId,
    List<PartValue<dynamic>> item, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/item/${itemId}');
    final Map<String, String> $headers = {
      'content-type': 'multipart/form-data',
    };
    final List<PartValue> $parts = item;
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
  Future<Response<ApiResponseDto>> getProfileOutfits({
    Map<String, dynamic>? queryParams,
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/outfit');
    final Map<String, dynamic> $params = queryParams ?? const {};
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
  Future<Response<ApiResponseDto>> getProfileOutfit(
    int outfitId, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/outfit/${outfitId}');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> addProfileOutfit(
    Map<String, dynamic> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/outfit');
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
  Future<Response<ApiResponseDto>> updateProfileOutfit(
    int outfitId,
    Map<String, dynamic> body, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/outfit/${outfitId}');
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
  Future<Response<ApiResponseDto>> generateProfileOutfitFromAllItems(
    int occasionId,
    String photoUrl, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/outfit/recommendation/${occasionId}');
    final Map<String, dynamic> $params = <String, dynamic>{'photo': photoUrl};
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
  Future<Response<ApiResponseDto>> generateProfileOutfitFromSelectedItems(
    int occasionId,
    String itemIds,
    String photoUrl, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/outfit/recommendation/selected/${occasionId}');
    final Map<String, dynamic> $params = <String, dynamic>{
      'itemIds': itemIds,
      'photo': photoUrl,
    };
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
  Future<Response<ApiResponseDto>> deleteProfileOutfit(
    int outfitId, {
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/outfit/${outfitId}');
    final Request $request = Request('DELETE', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> getAllItemBaseCategories({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/supercategory');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> getProfileItemBaseCategories({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/supercategory/my');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> getAllItemCategories({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/category');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> getProfileItemCategories({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/category/my');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> getAllItemSubcategories({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/subcategory');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> getProfileItemSubcategories({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/subcategory/my');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> getAllOccasions({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/occasion');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }

  @override
  Future<Response<ApiResponseDto>> getProfileOccasions({
    ApiClientTagEntity tag = const ApiClientTagEntity(),
  }) {
    final Uri $url = Uri.parse('/occasion/my');
    final Request $request = Request('GET', $url, client.baseUrl, tag: tag);
    return client.send<ApiResponseDto, ApiResponseDto>($request);
  }
}
