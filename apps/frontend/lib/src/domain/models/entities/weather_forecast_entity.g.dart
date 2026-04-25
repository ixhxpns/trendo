// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weather_forecast_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeatherForecastEntity _$WeatherForecastEntityFromJson(
  Map<String, dynamic> json,
) => WeatherForecastEntity(
  date: const StringToDateOnlyConverter().fromJson(json['date'] as String),
  maxTemperature: (json['maxTemp'] as num).toInt(),
  minTemperature: (json['minTemp'] as num).toInt(),
  icon: WeatherForecastEntity._fromJson(json['icon'] as String),
  feelsLike: (json['feelslike'] as num).toDouble(),
  humidity: (json['humidity'] as num).toInt(),
  windkph: (json['windkph'] as num).toDouble(),
  conditions: json['conditions'] as String,
);

Map<String, dynamic> _$WeatherForecastEntityToJson(
  WeatherForecastEntity instance,
) => <String, dynamic>{
  'date': const StringToDateOnlyConverter().toJson(instance.date),
  'maxTemp': instance.maxTemperature,
  'minTemp': instance.minTemperature,
  'icon': WeatherForecastEntity._toJson(instance.icon),
  'feelslike': instance.feelsLike,
  'humidity': instance.humidity,
  'windkph': instance.windkph,
  'conditions': instance.conditions,
};
