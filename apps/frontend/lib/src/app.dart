import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_cubit.dart';
import 'package:trendo/src/bloc/app/app_cubit.dart';
import 'package:trendo/src/bloc/app/app_state.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/bloc/auth/auth_state.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_cubit.dart';
import 'package:trendo/src/bloc/preferences/preferences_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/shopping/shopping_cubit.dart';
import 'package:trendo/src/bloc/subscriptions/subscriptions_cubit.dart';
import 'package:trendo/src/bloc/subscriptions/subscriptions_state.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/localizations/app_localisation_singleton.dart';
import 'package:trendo/src/navigation/router_config.dart';
import 'package:trendo/src/themes/app_theme.dart';
import 'localizations/app_localizations.dart';

final class TrendoApp extends StatefulWidget {
  const TrendoApp({super.key});

  @override
  State<TrendoApp> createState() => _TrendoAppState();
}

final class _TrendoAppState extends State<TrendoApp> {
  @override
  void initState() {
    AppLocalisationSingleton.init();
    context.read<AppCubit>().getTheme();
    // context.read<SubscriptionsCubit>().startSubscriptionListening(); // disable it only until the app is released
    context.read<AppCubit>().startNetworkListening();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthCubit, AuthState>(
          listenWhen: (previous, current) => previous.appAuthStatus != current.appAuthStatus,
          listener: (context, state) {
            if (state.appAuthStatus == AuthStatus.authenticated) {
              context.read<AppCubit>().initAdMob();
            } else if (state.appAuthStatus == AuthStatus.unauthenticated) {
              context.read<AuthCubit>().resetState();
              context.read<WardrobeCubit>().resetState();
              context.read<ProfileCubit>().resetState();
              context.read<PreferencesCubit>().resetState();
              context.read<InspirationCubit>().resetState();
              context.read<AiStylistCubit>().resetState();
              context.read<ShoppingCubit>().resetState();
              context.read<SubscriptionsCubit>().resetState();
            }
          },
        ),
        BlocListener<SubscriptionsCubit, SubscriptionsState>(
          listenWhen: (previous, current) => previous.subscriptionPurchasingStatus != current.subscriptionPurchasingStatus,
          listener: (context, state) {
            if (state.subscriptionPurchasingStatus == GeneralStatus.success || state.subscriptionPurchasingStatus == GeneralStatus.success) {
              // Get my (parent) profile because only parent can have subscription
              context.read<ProfileCubit>().getMyProfile();
              context.read<SubscriptionsCubit>().resetState();
            }
          },
        ),
        BlocListener<AppCubit, AppState>(
          listenWhen: (previous, current) => previous.internetConnectionStatus != current.internetConnectionStatus,
          listener: (context, state) {
            if (AppLocalisationSingleton.l10n != null) {
              switch (state.internetConnectionStatus) {
                case InternetConnectionStatus.connected:
                  OverlayService.showToastNotification(message: AppLocalisationSingleton.l10n!.backOnLine, type: ToastificationType.success);
                  break;
                case InternetConnectionStatus.disconnected:
                  OverlayService.showToastNotification(message: AppLocalisationSingleton.l10n!.noInternetConnection, type: ToastificationType.error);
                  break;
                case InternetConnectionStatus.slow:
                  OverlayService.showToastNotification(message: AppLocalisationSingleton.l10n!.slowInternetConnection, type: ToastificationType.info);
                  break;
              }
            }
          },
        ),
      ],
      child: BlocSelector<AppCubit, AppState, bool>(
        selector: (state) => state.isDark,
        builder: (context, isDark) {
          return ToastificationWrapper(
            config: ToastificationConfig(maxToastLimit: 2),
            child: MaterialApp.router(
              title: 'Trendo',
              theme: CustomAppTheme.light,
              darkTheme: CustomAppTheme.dark,
              themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
              debugShowCheckedModeBanner: false,
              routerConfig: AppRouterConfig.goRouter,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          );
        },
      ),
    );
  }
}
