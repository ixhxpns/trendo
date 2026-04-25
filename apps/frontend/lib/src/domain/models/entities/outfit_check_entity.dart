import 'package:trendo/src/resources/resources.dart';

class OutfitAiCheckEntity {
  final int? id;
  final String image;
  final String? overallFeedback;
  final List<OutfitAiCheckDetailEntity> styleAesthetic;
  final List<String> styleAestheticIcons = const [AppIcons.person, AppIcons.tshirt, AppIcons.chartLineUp];
  final List<OutfitAiCheckDetailEntity> colorPattern;
  final List<String> colorPatternIcons = const [AppIcons.circleHalfTilt, AppIcons.paintBrush, AppIcons.palette];
  final List<OutfitAiCheckDetailEntity> fitProportion;
  final List<String> fitProportionIcons = const [AppIcons.personSimple, AppIcons.userFocus, AppIcons.percent];
  final List<OutfitAiCheckDetailEntity> weatherOccasion;
  final List<String> weatherOccasionIcons = const [AppIcons.cloudSun, AppIcons.cheersFilled, AppIcons.wind];
  final int? occasionId;

  const OutfitAiCheckEntity({
    this.id,
    required this.image,
    this.overallFeedback,
    this.styleAesthetic = const [],
    this.colorPattern = const [],
    this.fitProportion = const [],
    this.weatherOccasion = const [],
    this.occasionId,
  });

  factory OutfitAiCheckEntity.fromJson(Map<String, dynamic> json) {
    return OutfitAiCheckEntity(
      id: json['id'] == null ? null : (json['id'] as num).toInt(),
      image: json['image'],
      occasionId: json['occasion'] == null ? null : json['occasion']['id'],
      overallFeedback: json['overallFeedback'],
      styleAesthetic: json['styleAesthetic'] == null ? [] : (json['styleAesthetic'] as List<dynamic>).map((item) => OutfitAiCheckDetailEntity.fromJson(item)).toList(),
      colorPattern: json['colorPattern'] == null ? [] : (json['colorPattern'] as List<dynamic>).map((item) => OutfitAiCheckDetailEntity.fromJson(item)).toList(),
      fitProportion: json['fitProportion'] == null ? [] : (json['fitProportion'] as List<dynamic>).map((item) => OutfitAiCheckDetailEntity.fromJson(item)).toList(),
      weatherOccasion: json['weatherOccasion'] == null ? [] : (json['weatherOccasion'] as List<dynamic>).map((item) => OutfitAiCheckDetailEntity.fromJson(item)).toList(),
    );
  }

  factory OutfitAiCheckEntity.fromServerJson(Map<String, dynamic> json) {
    final feedback = json.containsKey('aiStilystCheck') ? json['aiStilystCheck']['overall_feedback'] : json['overall_feedback'];
    final insights = json.containsKey('aiStilystCheck') ? json['aiStilystCheck']['insights'] : json['insights'];
    return OutfitAiCheckEntity(
      id: json['id'] == null ? null : (json['id'] as num).toInt(),
      image: json['image'],
      occasionId: json['occasion'] == null ? null : json['occasion']['id'],
      overallFeedback: feedback == null || feedback['summary'] == null ? null : feedback['summary'] as String,
      styleAesthetic: insights == null || insights['style_aesthetic_analysis'] == null
          ? []
          : (insights['style_aesthetic_analysis'] as List<dynamic>).map((item) => OutfitAiCheckDetailEntity.fromJson(item)).toList(),
      colorPattern: insights == null || insights['color_pattern_insights'] == null
          ? []
          : (insights['color_pattern_insights'] as List<dynamic>).map((item) => OutfitAiCheckDetailEntity.fromJson(item)).toList(),
      fitProportion: insights == null || insights['fit_proportion_feedback'] == null
          ? []
          : (insights['fit_proportion_feedback'] as List<dynamic>).map((item) => OutfitAiCheckDetailEntity.fromJson(item)).toList(),
      weatherOccasion: insights == null || insights['weather_occasion_suitability'] == null
          ? []
          : (insights['weather_occasion_suitability'] as List<dynamic>).map((item) => OutfitAiCheckDetailEntity.fromJson(item)).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id case final value?) 'id': value,
        if (image case final value) 'image': value,
        if (overallFeedback case final value) 'overallFeedback': value,
        if (styleAesthetic case final value) 'styleAesthetic': value.map((item) => item.toJson()).toList(),
        if (colorPattern case final value) 'colorPattern': value.map((item) => item.toJson()).toList(),
        if (fitProportion case final value) 'fitProportion': value.map((item) => item.toJson()).toList(),
        if (weatherOccasion case final value) 'weatherOccasion': value.map((item) => item.toJson()).toList(),
        if (occasionId case final value?) 'occasionId': value,
      };

  Map<String, dynamic> toServerJson() => {
        if (id case final value?) 'id': value,
        if (image case final value) 'image': value,
        if (occasionId case final value?) 'occasionId': value,
        'aiStilystCheck': {
          if (overallFeedback case final value?) 'overall_feedback': {'summary': value},
          'insights': {
            if (styleAesthetic case final value) 'style_aesthetic_analysis': value.map((item) => item.toJson()).toList(),
            if (colorPattern case final value) 'color_pattern_insights': value.map((item) => item.toJson()).toList(),
            if (fitProportion case final value) 'fit_proportion_feedback': value.map((item) => item.toJson()).toList(),
            if (weatherOccasion case final value) 'weather_occasion_suitability': value.map((item) => item.toJson()).toList(),
          },
        },
      };
}

class OutfitAiCheckDetailEntity {
  final String metric;
  final String description;

  const OutfitAiCheckDetailEntity({
    required this.metric,
    required this.description,
  });

  factory OutfitAiCheckDetailEntity.fromJson(Map<String, dynamic> json) {
    return OutfitAiCheckDetailEntity(
      metric: json['metric'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() => {
        'metric': metric,
        'description': description,
      };
}
