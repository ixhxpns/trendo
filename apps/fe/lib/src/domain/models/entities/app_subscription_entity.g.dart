// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_subscription_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppSubscriptionEntity _$AppSubscriptionEntityFromJson(
  Map<String, dynamic> json,
) => AppSubscriptionEntity(
  id: (json['id'] as num).toInt(),
  type: json['type'] as String,
  startDate: json['startDate'] as String,
  endDate: json['endDate'] as String,
  description: json['description'] as String? ?? '',
);

Map<String, dynamic> _$AppSubscriptionEntityToJson(
  AppSubscriptionEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'startDate': instance.startDate,
  'endDate': instance.endDate,
  'description': instance.description,
};
