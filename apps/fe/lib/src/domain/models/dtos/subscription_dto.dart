import 'package:json_annotation/json_annotation.dart';

part 'subscription_dto.g.dart';

@JsonSerializable()
class SubscriptionDto {
  final String type;
  final int startDate;
  final int endDate;
  final String description;

  const SubscriptionDto({
    required this.type,
    required this.startDate,
    required this.endDate,
    this.description = '',
  });

  factory SubscriptionDto.fromJson(Map<String, dynamic> json) => _$SubscriptionDtoFromJson(json);
  Map<String, dynamic> toJson() => _$SubscriptionDtoToJson(this);
}