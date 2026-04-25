import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/domain/models/entities/weather_forecast_entity.dart';

part 'weather_entity.g.dart';

@JsonSerializable()
class WeatherEntity {
  final String city;
  final List<WeatherForecastEntity> forecast;

  WeatherEntity({
    required this.city,
    required this.forecast,
  });

  factory WeatherEntity.fromJson(Map<String, dynamic> json) => _$WeatherEntityFromJson(json);
  Map<String, dynamic> toJson() => _$WeatherEntityToJson(this);
}
