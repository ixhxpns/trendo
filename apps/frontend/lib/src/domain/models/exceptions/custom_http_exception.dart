import 'package:trendo/src/domain/models/dtos/api_dto.dart';

class CustomHttpException {
  late final String details;
  String? code;
  int? status;

  CustomHttpException(dynamic error) {
    if (error is ApiResponseDto) {
      status = error.status;
      details = _parseDynamicError(error.data);
    } else if (error is List) {
      details = _parseDynamicError(error);
    } else if (error is String) {
      details = error;
    } else {
      details = error.toString();
    }
  }

  String _parseDynamicError(dynamic error) {
    if (error is List) {
      return _parseDynamicError(error.first);
    } else if (error is Map<String, dynamic>) {
      if (error['code'] is String) {
        code = error['code'] as String;
      }
      String? foundError;
      error.forEach((_, value)  {
        if (value is String) {
          foundError = value;
        }
      });
      if (foundError != null) {
        return foundError as String;
      } else {
        return error.toString();
      }
    } else if (error is String) {
      return error;
    } else {
      return error.toString();
    }
  }

  @override
  String toString() {
    return '[CustomHttpException]: $details';
  }
}
