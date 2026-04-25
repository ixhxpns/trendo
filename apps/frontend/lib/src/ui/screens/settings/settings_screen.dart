import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/app/app_cubit.dart';
import 'package:trendo/src/bloc/app/app_state.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/constants/external_links.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/domain/services/url_launcher_service.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/divider/settings_divider.dart';

final class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final iconColors = Theme.of(context).extension<IconColorsThemeExtension>();
    final Color? neutralIconColor = iconColors?.darkWhiteLightNull;
    final ColorFilter? neutralIconFilter = neutralIconColor != null ? ColorFilter.mode(neutralIconColor, BlendMode.srcIn) : null;

    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state.deletingProfileStatus == GeneralStatus.success) {
          context.read<AuthCubit>().appAuthStatus = AuthStatus.unauthenticated;
          context.goNamed(AppRouterLinks.welcome.name);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.settings),
        ),
        body: ListView(
          padding: EdgeInsets.symmetric(vertical: 27),
          children: [
            _SettingsListTitleWidget(title: context.l10n.account),
            const SettingsDivider(),
            _SettingsListItemWidget(
              leading: SvgPicture.asset(
                AppIcons.star,
                colorFilter: neutralIconFilter,
              ),
              title: context.l10n.trendoPro,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: AppColors.violet,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        SvgPicture.asset(AppIcons.starFilled, colorFilter: ColorFilter.mode(AppColors.white, BlendMode.srcIn)),
                        BlocSelector<ProfileCubit, ProfileState, bool>(
                          selector: (state) => state.myProfile?.subscription != null,
                          builder: (context, isSubscribed) => Text(
                            isSubscribed ? context.l10n.youPro : context.l10n.tryItOut,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 20,
                    color: Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNull,
                  )
                ],
              ),
              onTap: () => context.pushNamed(AppRouterLinks.subscriptions.name),
            ),
            const SettingsDivider(),
            _SettingsListItemWidget(
              leading: SvgPicture.asset(
                AppIcons.userGear,
                colorFilter: neutralIconFilter,
              ),
              title: context.l10n.profilePreferences,
              onTap: () => context.pushNamed(AppRouterLinks.profilePreferencesOverview.name),
            ),
            BlocSelector<ProfileCubit, ProfileState, bool>(
              selector: (state) => state.currentProfile?.isChild ?? false,
              builder: (context, isChild) => isChild
                  ? const SizedBox()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SettingsDivider(),
                        _SettingsListItemWidget(
                          leading: SvgPicture.asset(
                            AppIcons.lock,
                            colorFilter: neutralIconFilter,
                          ),
                          title: context.l10n.password,
                          onTap: () => context.pushNamed(AppRouterLinks.resetPassword.name),
                        ),
                      ],
                    ),
            ),
            const SettingsDivider(),
            BlocSelector<AppCubit, AppState, bool>(
              selector: (state) => state.isDark,
              builder: (context, darkMode) {
                return SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  title: Text('${context.l10n.dark} ${context.l10n.mode}', style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointDescription),
                  activeColor: AppColors.white,
                  activeTrackColor: AppColors.darkGreen,
                  inactiveTrackColor: AppColors.silver,
                  inactiveThumbColor: AppColors.white,
                  tileColor: Theme.of(context).brightness == Brightness.light ? AppColors.white : AppColors.dark2400,
                  value: darkMode,
                  onChanged: (value) {
                    context.read<AppCubit>().setTheme(value);
                  },
                );
              },
            ),
            const SizedBox(height: 20),
            _SettingsListTitleWidget(title: context.l10n.more),
            const SettingsDivider(),
            _SettingsListItemWidget(
              leading: Icon(
                Icons.format_list_bulleted_rounded,
                color: Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNull,
              ),
              title: context.l10n.privacyPolicy,
              onTap: () => UrlLauncherService.openUrlInExternalApp(ExternalLinks.privacyPolicy),
            ),
            const SettingsDivider(),
            _SettingsListItemWidget(
              leading: SvgPicture.asset(
                AppIcons.question,
                colorFilter: neutralIconFilter,
              ),
              title: context.l10n.help,
              onTap: () => UrlLauncherService.openUrlInExternalApp(ExternalLinks.contactUs),
            ),
            BlocSelector<ProfileCubit, ProfileState, bool>(
              selector: (state) => state.currentProfile?.isChild ?? false,
              builder: (context, isChild) => isChild
                  ? const SizedBox()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SettingsDivider(),
                        _SettingsListItemWidget(
                          title: context.l10n.deleteProfile,
                          showArrow: false,
                          trailing: SvgPicture.asset(AppIcons.trash, colorFilter: ColorFilter.mode(AppColors.red, BlendMode.srcIn)),
                          onTap: () => OverlayService.showAlertDialog(
                            context: context,
                            title: context.l10n.deleteProfile,
                            message: context.l10n.areYouSureToDeleteProfile,
                            okButtonText: context.l10n.delete,
                          ).then((delete) {
                            if (delete == true && context.mounted) {
                              context.read<ProfileCubit>().deleteProfile();
                            }
                          }),
                        ),
                      ],
                    ),
            ),
            const SettingsDivider(),
            _SettingsListItemWidget(
              title: context.l10n.logOut,
              showArrow: false,
              onTap: () => OverlayService.showAlertDialog(
                context: context,
                title: context.l10n.logOut,
                message: context.l10n.areYouSureToLogout,
                okButtonText: context.l10n.logOut,
              ).then((logout) {
                if (logout == true && context.mounted) {
                  context.read<AuthCubit>().appAuthStatus = AuthStatus.unauthenticated;
                  context.goNamed(AppRouterLinks.welcome.name);
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}

final class _SettingsListTitleWidget extends StatelessWidget {
  const _SettingsListTitleWidget({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: CustomLayoutPadding.defaultScreenLargePadding.left, right: CustomLayoutPadding.defaultScreenLargePadding.right, bottom: 16),
      child: Text(title, style: Theme.of(context).extension<CustomTextThemeExtension>()?.gridSelectorLabelStyle),
    );
  }
}

final class _SettingsListItemWidget extends StatelessWidget {
  const _SettingsListItemWidget({
    required this.title,
    this.leading,
    this.showArrow = true,
    this.onTap,
    this.trailing,
  });

  final Widget? leading;
  final Widget? trailing;
  final String title;
  final bool showArrow;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: leading,
      title: Text(title),
      tileColor: Theme.of(context).brightness == Brightness.light ? AppColors.white : AppColors.dark2400,
      titleTextStyle: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointDescription,
      trailing: trailing ?? (showArrow ? Icon(Icons.arrow_forward_ios, size: 20, color: Theme.of(context).brightness == Brightness.light ? AppColors.night : AppColors.lightBlueDarkTheme) : null),
      contentPadding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultScreenLargePadding.left),
      onTap: onTap,
    );
  }
}
