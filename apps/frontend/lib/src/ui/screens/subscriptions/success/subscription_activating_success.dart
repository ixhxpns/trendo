import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';

class SubscriptionActivatingSuccess extends StatelessWidget {
  const SubscriptionActivatingSuccess({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(left: 16, right: 16, top: 50, bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                Theme.of(context).brightness == Brightness.light ? AppImages.logoBlack : AppImages.logo,
                fit: BoxFit.fitWidth,
              ),
              const SizedBox(height: 16),
              Text(
                context.l10n.welcomeTrendoPro,
                style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionScreenHeader,
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  context.l10n.youHaveFullAccess,
                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionScreenDescription,
                ),
              ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.violet),
                onPressed: () {
                  //todo possible inspiration
                  context.goNamed(AppRouterLinks.wardrobe.name);
                },
                child: Text(context.l10n.letsGo),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
