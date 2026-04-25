import 'package:json_annotation/json_annotation.dart';

part 'weather_dto.g.dart';

@JsonSerializable()
class WeatherDto {
  final double lat;
  final double lon;
  final int from;
  final int to;

  const WeatherDto({
    required this.lat,
    required this.lon,
    required this.from,
    required this.to,
  });

  factory WeatherDto.fromJson(Map<String, dynamic> json) => _$WeatherDtoFromJson(json);
  Map<String, dynamic> toJson() => _$WeatherDtoToJson(this);
}
