// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiResponseDto _$ApiResponseDtoFromJson(Map<String, dynamic> json) =>
    ApiResponseDto(
      isError: json['isError'] as bool,
      status: (json['status'] as num).toInt(),
      data: json['data'],
    );

Map<String, dynamic> _$ApiResponseDtoToJson(ApiResponseDto instance) =>
    <String, dynamic>{
      'isError': instance.isError,
      'status': instance.status,
      'data': instance.data,
    };
