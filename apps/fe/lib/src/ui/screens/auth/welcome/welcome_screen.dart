import 'dart:async';
import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/bloc/auth/auth_state.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/privacy_policy/privacy_policy_widget.dart';

final class WelcomeScreen extends StatefulWidget {
  WelcomeScreen({super.key});

  final List<String> images = [
    AppImages.welcomeBackground1,
    AppImages.welcomeBackground2,
    AppImages.welcomeBackground3,
  ];

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

final class _WelcomeScreenState extends State<WelcomeScreen> {
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) return;
      setState(() {
        _currentPage = (_currentPage + 1) % widget.images.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) => previous.socialAuthStatus != current.socialAuthStatus,
      listener: (context, state) async {
        if (state.socialAuthStatus == AuthStatus.authenticated) {
          if (context.canPop()) {
            context.pop();
          }
          context.goNamed(state.isNewSocialUser ? AppRouterLinks.registration.name : AppRouterLinks.inspiration.name);
        }
      },
      child: Scaffold(
        body: Stack(
          alignment: AlignmentDirectional.bottomCenter,
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                child: Image(
                  key: ValueKey(_currentPage),
                  image: AssetImage(widget.images[_currentPage]),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
            _InformationWidget(),
          ],
        ),
      ),
    );
  }
}

final class _InformationWidget extends StatelessWidget {
  const _InformationWidget();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            tileMode: TileMode.clamp,
            colors: <Color>[
              AppColors.black.withValues(alpha: 0),
              AppColors.black.withValues(alpha: 0.6),
              AppColors.black,
              AppColors.black,
              AppColors.black,
            ],
          ),
        ),
        child: Padding(
          padding: CustomLayoutPadding.defaultScreenPadding.copyWith(bottom: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 100),
              const _LogoDescriptionWidget(),
              const SizedBox(height: 36),
              const _AccountContainerWidget(),
              const SizedBox(height: 24),
              SafeArea(
                top: false,
                child: PrivacyPolicyWidget(
                  textColor: AppColors.silver,
                  linkStyle: const TextStyle(
                    color: AppColors.silver,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.silver,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _LogoDescriptionWidget extends StatelessWidget {
  const _LogoDescriptionWidget();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Image(
          image: AssetImage(AppImages.logo),
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.designedForYou,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}

final class _AccountContainerWidget extends StatelessWidget {
  const _AccountContainerWidget();

  void _showAuthBottomSheet(BuildContext context, bool isLogin) {
    OverlayService.showBottomSheet(context: context, children: [_AuthenticatorBottomSheetWidget(isLogin: isLogin)]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FilledButton(
          onPressed: () {
            _showAuthBottomSheet(context, false);
          },
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.white,
            foregroundColor: AppColors.night,
            side: const BorderSide(color: AppColors.flashWhite),
          ),
          child: Text(context.l10n.createAccount),
        ),
        const SizedBox(height: 24),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: '${context.l10n.alreadyUser} ',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            children: [
              TextSpan(
                text: context.l10n.logInHere,
                style: const TextStyle(color: AppColors.blue),
                recognizer: TapGestureRecognizer()..onTap = () => _showAuthBottomSheet(context, true),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _AuthenticatorBottomSheetWidget extends StatelessWidget {
  const _AuthenticatorBottomSheetWidget({required this.isLogin});

  final bool isLogin;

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
                  isLogin ? context.l10n.logIn : context.l10n.createAccount,
                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => context.pushNamed(isLogin ? AppRouterLinks.login.name : AppRouterLinks.registration.name),
                  child: Text(isLogin ? context.l10n.logInWithEmail : context.l10n.continueWithEmail),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => context.read<AuthCubit>().loginWithGoogle(() => context.read<ProfileCubit>().getCurrentProfile()),
                  icon: SvgPicture.asset(AppIcons.googleLogo),
                  label: Text(isLogin ? context.l10n.logInWithGoogle : context.l10n.continueWithGoogle),
                ),
                const SizedBox(height: 16),
                Platform.isIOS
                    ? ElevatedButton.icon(
                        onPressed: () => context.read<AuthCubit>().loginWithApple(() => context.read<ProfileCubit>().getCurrentProfile()),
                        icon: SvgPicture.asset(AppIcons.appleLogo),
                        label: Text(isLogin ? context.l10n.logInWithApple : context.l10n.continueWithApple),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.night,
                          foregroundColor: AppColors.white,
                        ),
                      )
                    : const SizedBox(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
