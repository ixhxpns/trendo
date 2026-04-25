import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/bloc/auth/auth_state.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/navigation/router_links.dart';

final class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void _goToAiCheck(BuildContext context) {
    context.goNamed(AppRouterLinks.aiStylist.name);
    FlutterNativeSplash.remove();
  }

  @override
  Widget build(BuildContext context) {
    context.read<AuthCubit>().checkAuthToken();
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthCubit, AuthState>(
          listenWhen: (previous, current) => previous.appAuthStatus != current.appAuthStatus,
          listener: (context, state) {
            if (state.appAuthStatus == AuthStatus.authenticated) {
              context.read<ProfileCubit>().getCurrentProfile(getParentAlso: true);
            } else if (state.appAuthStatus == AuthStatus.unauthenticated) {
              _goToAiCheck(context);
            }
          },
        ),
        BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) => previous.gettingCurrentProfileStatus != current.gettingCurrentProfileStatus,
          listener: (context, state) {
            if (state.gettingCurrentProfileStatus == GeneralStatus.success) {
              context.goNamed(AppRouterLinks.inspiration.name);
              FlutterNativeSplash.remove();
            } else if (state.gettingCurrentProfileStatus == GeneralStatus.error) {
              _goToAiCheck(context);
            }
          },
        ),
      ],
      child: const Scaffold(),
    );
  }
}
