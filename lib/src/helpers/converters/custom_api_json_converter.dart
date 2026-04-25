import 'dart:async';
import 'dart:io';
import 'package:chopper/chopper.dart';
import 'package:trendo/src/domain/services/logger_service.dart';
import 'package:trendo/src/domain/models/dtos/api_dto.dart';

final class CustomApiJsonConverter extends JsonConverter {
  const CustomApiJsonConverter();
  static final LoggerService _logger = LoggerService(name: 'CustomApiJsonConverter');

  @override
  FutureOr<Response<BodyType>> convertResponse<BodyType, InnerType>(Response response) async {
    final jsonRes = await super.convertResponse(response);
    final dynamic body = jsonRes.body;
    BodyType convertedBody;
    try {
      convertedBody = ApiResponseDto.fromJson(body) as BodyType;
    } catch (_) {
      convertedBody = ApiResponseDto(isError: false, status: jsonRes.base.statusCode, data: body) as BodyType;
    }
    return jsonRes.copyWith<BodyType>(body: convertedBody);
  }

  @override
  Future<Response> convertError<BodyType, InnerType>(Response response) async {
    ApiResponseDto errorResponse;
    if (response.error != null) {
      final jsonError = await super.convertError(response);
      errorResponse = _parseError(error: jsonError.error, status: jsonError.base.statusCode);
    } else if (response.body != null) {
      final jsonBody = await super.convertResponse(response);
      errorResponse = _parseError(error: jsonBody.body, status: jsonBody.base.statusCode);
    } else {
      errorResponse = _parseError(error: 'Something went wrong!');
    }
    return response.copyWith(body: null, bodyError: errorResponse);
  }

  ApiResponseDto _parseError({dynamic error, int status = HttpStatus.internalServerError}) {
    _logger.logError(method: '_parseError', message: '$error');
    if (error is Map<String, dynamic> && error.containsKey('isError')) {
      return ApiResponseDto.fromJson(error);
    } else if (error is List) {
      return _parseError(error: error.first, status: status);
    } else {
      return ApiResponseDto(isError: true, status: status, data: error);
    }
  }
}
