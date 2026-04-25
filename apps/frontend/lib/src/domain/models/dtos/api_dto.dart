import 'package:json_annotation/json_annotation.dart';

part 'api_dto.g.dart';

@JsonSerializable()
class ApiResponseDto {
  final bool isError;
  final int status;
  final dynamic data;

  ApiResponseDto({required this.isError, required this.status, required this.data});

  factory ApiResponseDto.fromJson(Map<String, dynamic> json) => _$ApiResponseDtoFromJson(json);
  Map<String, dynamic> toJson() => _$ApiResponseDtoToJson(this);

  @override
  String toString() {
    return 'ApiResponseDto(isError: $isError, status: $status, data: $data)';
  }
}