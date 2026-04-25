import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trendo/src/bloc/app/app_state.dart';
import 'package:trendo/src/constants/storage_keys.dart';
import 'package:trendo/src/domain/interfaces/reset_state_interface.dart';
import 'package:trendo/src/domain/services/admob_service.dart';
import 'package:trendo/src/domain/services/network_service.dart';
import 'package:trendo/src/domain/services/storage_service.dart';

final class AppCubit extends Cubit<AppState> implements ResetStateInterface {
  AppCubit({
    required AppStorageService appStorageService,
    required NetworkService networkService,
    required AdMobService admobService,
  })  : _appStorageService = appStorageService,
        _networkService = networkService,
        _adMobService = admobService,
        super(const AppState());

  final AppStorageService _appStorageService;
  final NetworkService _networkService;
  final AdMobService _adMobService;

  @override
  void resetState({bool clearStorage = true}) {
    emit(const AppState());
  }

  Future<void> getTheme() async {
    final bool? isDark = await _appStorageService.getData<bool>(AppStorageKeys.darkMode);
    if (isDark != null) {
      emit(state.copyWith(isDark: isDark));
    } else {
      emit(state.copyWith(isDark: false));
    }
  }

  Future<void> setTheme(bool newValue) async {
    await _appStorageService.setData<bool>(AppStorageKeys.darkMode, newValue);
    emit(state.copyWith(isDark: newValue));
  }

  void startNetworkListening() {
    _networkService.getListener().listen((status) {
      emit(state.copyWith(internetConnectionStatus: status));
    });
  }

  Future<void> initAdMob() async {
    await _adMobService.requestTrackingPermission();
  }

  @override
  Future<void> close() {
    _networkService.close();
    return super.close();
  }
}
