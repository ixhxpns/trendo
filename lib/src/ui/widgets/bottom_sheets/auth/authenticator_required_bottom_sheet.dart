import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/bloc/auth/auth_state.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/themes/layout_padding.dart';

final class AuthenticatorRequiredBottomSheetWidget extends StatelessWidget {
  const AuthenticatorRequiredBottomSheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
        child: BlocSelector<AuthCubit, AuthState, bool>(
          selector: (state) => state.socialAuthStatus == AuthStatus.loading,
          builder: (context, isLoading) => AbsorbPointer(
            absorbing: isLoading,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.loginToUnlockExperienceApp,
                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => context.goNamed(AppRouterLinks.welcome.name),
                  child: Text(context.l10n.logIn),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
