import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/helpers/converters/string_to_date_only_converter.dart';

part 'weather_forecast_entity.g.dart';

@JsonSerializable()
class WeatherForecastEntity {
  @StringToDateOnlyConverter()
  final DateTime date;
  @JsonKey(name: 'maxTemp')
  final int maxTemperature;
  @JsonKey(name: 'minTemp')
  final int minTemperature;
  @JsonKey(
    fromJson: _fromJson,
    toJson: _toJson,
  )
  final String icon;
  @JsonKey(name: 'feelslike')
  final double feelsLike;
  final int humidity;
  final double windkph;
  final String conditions;

  const WeatherForecastEntity({
    required this.date,
    required this.maxTemperature,
    required this.minTemperature,
    required this.icon,
    required this.feelsLike,
    required this.humidity,
    required this.windkph,
    required this.conditions,
  });

  factory WeatherForecastEntity.fromJson(Map<String, dynamic> json) => _$WeatherForecastEntityFromJson(json);
  Map<String, dynamic> toJson() => _$WeatherForecastEntityToJson(this);

  static String _fromJson(String value) => value.startsWith('http') ? value : 'https:$value';

  static String _toJson(String value) => value;
}
