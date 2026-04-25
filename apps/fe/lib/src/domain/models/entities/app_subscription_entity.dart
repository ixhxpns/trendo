import 'package:json_annotation/json_annotation.dart';

part 'app_subscription_entity.g.dart';

@JsonSerializable()
class AppSubscriptionEntity {
  final int id;
  final String type;
  final String startDate;
  final String endDate;
  final String description;

  const AppSubscriptionEntity({
    required this.id,
    required this.type,
    required this.startDate,
    required this.endDate,
    this.description = '',
});

  factory AppSubscriptionEntity.fromJson(Map<String, dynamic> json) => _$AppSubscriptionEntityFromJson(json);
  Map<String, dynamic> toJson() => _$AppSubscriptionEntityToJson(this);
}