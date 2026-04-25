import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/preferences/preferences_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/domain/models/entities/profile_entity.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';

const String _accountCreationWidgetId = 'accountCreationInfo';
const String _actionButtonsWidgetId = 'actionButtons';

final class ProfilePreferencesStartScreen extends StatelessWidget {
  const ProfilePreferencesStartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<ProfileCubit>().getCurrentProfile(getParentAlso: true);
    return Scaffold(
      body: Padding(
        padding: CustomLayoutPadding.defaultScreenLargePadding,
        child: Center(
          child: CustomMultiChildLayout(
            delegate: _ScreenLayoutDelegate(),
            children: [
              LayoutId(id: _accountCreationWidgetId, child: const _AccountCreationInfoWidget()),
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
    return BlocBuilder<ProfileCubit, ProfileState>(
      buildWhen: (previous, current) => previous.currentProfile != current.currentProfile || previous.myProfile != current.myProfile,
      builder: (context, state) {
        final String parentName = state.myProfile?.firstName ?? '';
        final String currentName = state.currentProfile?.firstName ?? '';
        final bool isChild = state.currentProfile?.isChild ?? false;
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
              isChild ? context.l10n.weHaveCreatedChildAccount(currentName, parentName) : context.l10n.weHaveCreatedYourAccount(parentName),
              textAlign: TextAlign.center,
              style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointTitle,
            ),
            const SizedBox(height: 8),
            Text(
              isChild ? context.l10n.itsTimToSetPreferences : context.l10n.itsTimToSetYourPreferences,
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
          BlocSelector<ProfileCubit, ProfileState, ProfileEntity?>(
            selector: (state) => state.currentProfile,
            builder: (context, profile) => FilledButton(
              onPressed: () {
                context.read<PreferencesCubit>().getAllPreferences(getChildThemes: profile?.isChild ?? false);
                context.pushNamed(AppRouterLinks.profilePreferencesStep.name, pathParameters: {'step': '1'});
              },
              child: Text(profile?.isChild ?? false ? context.l10n.setChildPreferences(profile?.firstName ?? '') : context.l10n.startAdjustingMyPreferences),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              context.goNamed(AppRouterLinks.inspiration.name);
            },
            child: Text(
              context.l10n.iWillDoItLater,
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
    layoutChild(_accountCreationWidgetId, BoxConstraints.tight(Size(size.width, maxAccountCreationWidgetHeight)));
    layoutChild(_actionButtonsWidgetId, BoxConstraints.loose(Size(size.width, maxActionButtonsWidgetHeight)));
    positionChild(_accountCreationWidgetId, Offset(0, size.height / 2 - maxAccountCreationWidgetHeight / 2));
    positionChild(_actionButtonsWidgetId, Offset(0, size.height - maxActionButtonsWidgetHeight));
  }

  @override
  bool shouldRelayout(covariant MultiChildLayoutDelegate oldDelegate) {
    return true;
  }
}
