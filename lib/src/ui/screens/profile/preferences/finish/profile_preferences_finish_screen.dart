import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/domain/models/entities/profile_entity.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';

const String _accountFinishWidgetId = 'accountFinishInfo';
const String _actionButtonsWidgetId = 'actionButtons';

final class ProfilePreferencesFinishScreen extends StatelessWidget {
  const ProfilePreferencesFinishScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: CustomLayoutPadding.defaultScreenLargePadding,
        child: Center(
          child: CustomMultiChildLayout(
            delegate: _ScreenLayoutDelegate(),
            children: [
              LayoutId(id: _accountFinishWidgetId, child: const _AccountCreationInfoWidget()),
              LayoutId(id: _actionButtonsWidgetId, child: const _ActionButtonsWidget()),
            ],
          ),
        ),
      ),
    );
  }
}

final class _AccountCreationInfoWidget extends StatelessWidget {
  const _AccountCreationInfoWidget();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ProfileCubit, ProfileState, ProfileEntity?>(
      selector: (state) => state.currentProfile,
      builder: (context, profile) {
        final String profileName = profile?.firstName ?? '';
        final bool isChild = profile?.isChild ?? false;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              AppIcons.checkmarkFilled,
              width: 64,
              height: 64,
            ),
            const SizedBox(height: 16),
            Text(
              isChild ? context.l10n.weHaveSetEverythingForChild(profileName) : context.l10n.youWereAllSet(profileName),
              textAlign: TextAlign.center,
              style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointTitle,
            ),
            const SizedBox(height: 8),
            Text(
              isChild ? context.l10n.youCanChangePreferencesInChildSettings : context.l10n.youCanChangePreferencesInSettings,
              textAlign: TextAlign.center,
              style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistDescription,
            ),
          ],
        );
      },
    );
  }
}

final class _ActionButtonsWidget extends StatelessWidget {
  const _ActionButtonsWidget();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          BlocSelector<ProfileCubit, ProfileState, bool>(
            selector: (state) => state.currentProfile?.isChild ?? false,
            builder: (context, isChild) => FilledButton(
              onPressed: () {
                context.goNamed(isChild ? AppRouterLinks.profile.name : AppRouterLinks.inspiration.name);
              },
              child: Text(isChild ? context.l10n.thankYou : context.l10n.startExploring),
            ),
          ),
        ],
      ),
    );
  }
}

final class _ScreenLayoutDelegate extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    const double maxAccountCreationWidgetHeight = 300;
    const double maxActionButtonsWidgetHeight = 150;
    layoutChild(_accountFinishWidgetId, BoxConstraints.tight(Size(size.width, maxAccountCreationWidgetHeight)));
    layoutChild(_actionButtonsWidgetId, BoxConstraints.loose(Size(size.width, maxActionButtonsWidgetHeight)));
    positionChild(_accountFinishWidgetId, Offset(0, size.height / 2 - maxAccountCreationWidgetHeight / 2));
    positionChild(_actionButtonsWidgetId, Offset(0, size.height - maxActionButtonsWidgetHeight));
  }

  @override
  bool shouldRelayout(covariant MultiChildLayoutDelegate oldDelegate) {
    return true;
  }
}
