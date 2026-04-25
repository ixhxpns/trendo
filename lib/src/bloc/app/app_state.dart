import 'package:equatable/equatable.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

class AppState extends Equatable {
  const AppState({
    this.isDark = false,
    this.internetConnectionStatus = InternetConnectionStatus.connected,
  });

  final bool isDark;
  final InternetConnectionStatus internetConnectionStatus;

  AppState copyWith({
    bool? isDark,
    InternetConnectionStatus? internetConnectionStatus,
  }) {
    return AppState(
      isDark: isDark ?? this.isDark,
      internetConnectionStatus: internetConnectionStatus ?? this.internetConnectionStatus,
    );
  }

  @override
  List<Object?> get props => [
        isDark,
        internetConnectionStatus,
      ];
}
