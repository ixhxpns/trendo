import 'dart:io';

class AiStylistDto {
  final int? occasionId;
  final File? image;
  final int? temperature;
  final String? specificEvent;
  final String? dressCode;
  final String? duration;
  final String? activities;
  final double? feelsLike;
  final int? humidity;
  final double? windkph;
  final String? conditions;

  const AiStylistDto({
    this.occasionId,
    this.image,
    this.temperature,
    this.specificEvent,
    this.dressCode,
    this.duration,
    this.activities,
    this.feelsLike,
    this.humidity,
    this.windkph,
    this.conditions,
  });

  AiStylistDto copyWith({
    int? occasionId,
    File? image,
    int? temperature,
    String? specificEvent,
    String? dressCode,
    String? duration,
    String? activities,
    double? feelsLike,
    int? humidity,
    double? windkph,
    String? conditions,
  }) {
    return AiStylistDto(
      occasionId: occasionId ?? this.occasionId,
      image: image ?? this.image,
      temperature: temperature ?? this.temperature,
      specificEvent: specificEvent ?? this.specificEvent,
      dressCode: dressCode ?? this.dressCode,
      duration: duration ?? this.duration,
      activities: activities ?? this.activities,
      feelsLike: feelsLike ?? this.feelsLike,
      humidity: humidity ?? this.humidity,
      windkph: windkph ?? this.windkph,
      conditions: conditions ?? this.conditions,
    );
  }

  Map<String, dynamic> toJson() => {
        if (image case final value?) 'image': value.path,
        if (temperature case final value?) 'temperature': value,
        if (specificEvent case final value?) 'specificEvent': value,
        if (dressCode case final value?) 'dressCode': value,
        if (duration case final value?) 'duration': value,
        if (activities case final value?) 'activities': value,
        if (activities case final value?) 'activities': value,
        if (feelsLike case final value?) 'feelslike': value,
        if (humidity case final value?) 'humidity': value,
        if (windkph case final value?) 'windkph': value,
        if (conditions case final value?) 'conditions': value,
      };
}
