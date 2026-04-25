import 'dart:developer' as developer;

final class LoggerService {
  LoggerService({required String name}) : _name = name;

  final String _name;

  void logError({required String method, required String message}) {
    developer.log('ERROR: $message', name: '$_name/$method', level: 1000);
  }

  void logInfo({required String method, required String message}) {
    developer.log(message, name: '$_name/$method', level: 800);
  }
}
