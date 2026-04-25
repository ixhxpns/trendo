import 'package:equatable/equatable.dart';
import 'package:trendo/src/enums/general_status_enum.dart';

class SubscriptionsState extends Equatable {
  const SubscriptionsState({
    this.reason,
    this.subscriptionPurchasingStatus = GeneralStatus.initial,
  });

  final int? reason;
  final GeneralStatus subscriptionPurchasingStatus;

  SubscriptionsState copyWith({
    int? reason,
    GeneralStatus? subscriptionPurchasingStatus,
    GeneralStatus? subscriptionSavingStatus,
    GeneralStatus? subscriptionUpdatingStatus,
  }) {
    return SubscriptionsState(
      reason: reason ?? this.reason,
      subscriptionPurchasingStatus: subscriptionPurchasingStatus ?? this.subscriptionPurchasingStatus,
    );
  }

  @override
  List<Object?> get props => [
        reason,
        subscriptionPurchasingStatus,
      ];
}
