import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart' show CustomTextThemeExtension;


class SubscriptionCancelingSuccess extends StatelessWidget {
  const SubscriptionCancelingSuccess({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(left: 16, right: 16, top: 50, bottom: 24),
          child: Column(
            children: [
              Image.asset(
                AppImages.logoBlack,
                fit: BoxFit.fitWidth,
              ),
              const SizedBox(height: 16),
              Text(
                context.l10n.soSad,
                style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionScreenHeader,
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  context.l10n.youHaveFullAccess,
                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionScreenDescription,
                ),
              ),
              Text(
                context.l10n.yourTrendoProBenefitsStayActive,
                style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointTitle,
              ),
              const Spacer(),
              FilledButton(
                onPressed: () {
                  //todo possible inspiration
                  context.goNamed(AppRouterLinks.wardrobe.name);
                },
                child: Text(context.l10n.gotIt),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
