import 'dart:async';

import 'package:internet_connection_checker/internet_connection_checker.dart';

final class NetworkService {
  NetworkService();

  late final Stream<InternetConnectionStatus> connectionListener;

  late final InternetConnectionChecker _checker;

  Stream<InternetConnectionStatus> getListener() {
    _checker = InternetConnectionChecker.instance;
    connectionListener = _checker.onStatusChange;
    return connectionListener;
  }

  close() {
    connectionListener.drain();
    _checker.dispose();
  }
}
