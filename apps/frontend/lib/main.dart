import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:trendo/src/app.dart';
import 'package:trendo/src/configurations/bloc_config.dart';
import 'package:appsflyer_sdk/appsflyer_sdk.dart';

void main() async{
  FlutterNativeSplash.preserve(widgetsBinding: WidgetsFlutterBinding.ensureInitialized());

  WidgetsFlutterBinding.ensureInitialized();


  final AppsFlyerOptions options = AppsFlyerOptions(
    afDevKey: 'dcRDxzQhgFsR9yiaRAhsgf',
    appId: '6745490683',
    // Issue #16: keep AppsFlyer SDK debug logs out of release builds.
    showDebug: !kReleaseMode,
    timeToWaitForATTUserAuthorization: 30,

  );

  final AppsflyerSdk appsflyerSdk = AppsflyerSdk(options);

  await appsflyerSdk.initSdk(
    registerConversionDataCallback: true,
    registerOnAppOpenAttributionCallback: true,
    registerOnDeepLinkingCallback: true,
  );

  runApp(
    MultiRepositoryProvider(
      providers: getRepositories(),
      child: MultiBlocProvider(
        providers: getCubits(),
        child: const TrendoApp(),
      ),
    ),
  );
}