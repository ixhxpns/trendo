import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/auth/authenticator_required_bottom_sheet.dart';

final class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Theme.of(context).brightness == Brightness.light ? AppColors.seaSalt : AppColors.dark2300, width: 1, style: BorderStyle.solid)),
        ),
        position: DecorationPosition.foreground,
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (int index) {
            if (context.read<AuthCubit>().state.appAuthStatus == AuthStatus.unauthenticated) {
              OverlayService.showBottomSheet(context: context, children: [AuthenticatorRequiredBottomSheetWidget()]);
            } else {
              navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
            }
          },
          destinations: [
            NavigationDestination(
              icon: SvgPicture.asset(AppIcons.tabWardrobe),
              selectedIcon: SvgPicture.asset(AppIcons.tabWardrobeSelected),
              label: context.l10n.wardrobe,
            ),
            NavigationDestination(
              icon: SvgPicture.asset(AppIcons.tabInspiration),
              selectedIcon: SvgPicture.asset(AppIcons.tabInspirationSelected),
              label: context.l10n.inspiration,
            ),
            NavigationDestination(
              icon: SvgPicture.asset(AppIcons.tabAiStylist),
              selectedIcon: SvgPicture.asset(AppIcons.tabAiStylistSelected),
              label: context.l10n.aiStylist,
            ),
            NavigationDestination(
              icon: SvgPicture.asset(AppIcons.tabShopping),
              selectedIcon: SvgPicture.asset(AppIcons.tabShoppingSelected),
              label: context.l10n.shopping,
            ),
            NavigationDestination(
              icon: SvgPicture.asset(AppIcons.tabProfile),
              selectedIcon: SvgPicture.asset(AppIcons.tabProfileSelected),
              label: context.l10n.profile,
            ),
          ],
        ),
      ),
    );
  }
}
