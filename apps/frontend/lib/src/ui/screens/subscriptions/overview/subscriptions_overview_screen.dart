import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/bloc/subscriptions/subscriptions_cubit.dart';
import 'package:trendo/src/bloc/subscriptions/subscriptions_state.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/subscription/subscription_point_widget.dart';

final class SubscriptionsOverviewScreen extends StatelessWidget {
  const SubscriptionsOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SubscriptionsCubit, SubscriptionsState>(
      listener: (context, state) {
        if (state.subscriptionPurchasingStatus == GeneralStatus.success) {
          context.goNamed(AppRouterLinks.subscriptionsActivating.name);
        } else if (state.subscriptionPurchasingStatus == GeneralStatus.error) {
          OverlayService.showToastNotification(message: context.l10n.somethingWentWrong, type: ToastificationType.error);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.proVersion),
        ),
        body: BlocSelector<ProfileCubit, ProfileState, bool>(
          selector: (state) => state.myProfile?.subscription != null,
          builder: (context, isSubscriptionActive) {
            return ListView(
              children: [
                _HeaderImage(),
                isSubscriptionActive ? _ActiveHeaderText() : _DisabledHeaderText(),
                _PointsContent(),
                isSubscriptionActive
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: TextButton(
                          onPressed: () {
                            context.read<SubscriptionsCubit>().cancelSubscription();
                            // context.goNamed(AppRouterLinks.subscriptionsReason.name);
                          },
                          child: Text(
                            context.l10n.cancelProPlan,
                            style: TextStyle(color: AppColors.red),
                          ),
                        ),
                      )
                    : _ActivateButtonPart(
                        onTap: () {
                          context.read<SubscriptionsCubit>().purchaseSubscription();
                        },
                      ),
              ],
            );
          },
        ),
      ),
    );
  }
}

final class _ActivateButtonPart extends StatelessWidget {
  final Function() onTap;

  const _ActivateButtonPart({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Container(
            height: 1,
            color: Theme.of(context).brightness == Brightness.light ? AppColors.whiteSmoke : AppColors.dark2500,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 8),
            child: BlocSelector<SubscriptionsCubit, SubscriptionsState, bool>(
              selector: (state) => state.subscriptionPurchasingStatus == GeneralStatus.loading,
              builder: (context, isLoading) => FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.violet),
                onPressed: isLoading ? null : onTap,
                child: isLoading
                    ? const ProgressLoaderWidget(isButtonLoader: true)
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(context.l10n.startFreeTrial),
                          Text('Then \$10.99/month', style: TextStyle(fontSize: 14)),
                        ],
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '14-days free trial, then ',
                  ),
                  TextSpan(
                    text: '\$10.99/month. ',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: 'Auto-renews until canceled. Cancel anytime in your account settings. No charge if canceled during trial.',
                  ),
                ],
                style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPrice,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _HeaderImage extends StatelessWidget {
  const _HeaderImage();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16, left: 16, right: 16),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: Image.asset(
          AppImages.proImage,
          fit: BoxFit.fitWidth,
        ),
      ),
    );
  }
}

final class _ActiveHeaderText extends StatelessWidget {
  const _ActiveHeaderText();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Text(
        context.l10n.proPlanGivesYou,
        style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointTitle,
      ),
    );
  }
}

final class _DisabledHeaderText extends StatelessWidget {
  const _DisabledHeaderText();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Text(
            context.l10n.upgradeToElevateYourStyle,
            style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionScreenHeader,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              context.l10n.theTrendoProPackageGivesYouAccessBest,
              style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionScreenDescription,
            ),
          ),
          Text(
            context.l10n.whatYouGetWithProVersion,
            style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointTitle,
          ),
          const SizedBox(
            height: 16,
          ),
        ],
      ),
    );
  }
}

final class _PointsContent extends StatelessWidget {
  const _PointsContent();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          SubscriptionPointWidget(
            title: context.l10n.wardrobeTwoDots,
            description: context.l10n.organizeManageYourClosetDigitally,
            showPlus: true,
          ),
          SubscriptionPointWidget(
            title: context.l10n.aiOutfitFeedback,
            description: context.l10n.receivePersonalizedOutfitFeedback,
            showPlus: true,
          ),
          SubscriptionPointWidget(
            title: context.l10n.shoppingTwoDots,
            description: context.l10n.discoverCuratedShoppingSuggestions,
            showPlus: true,
          ),
          SubscriptionPointWidget(
            title: context.l10n.inspirationSearch,
            description: context.l10n.exploreEndlessFashionInspiration,
            showPlus: true,
          ),
          SubscriptionPointWidget(
            title: context.l10n.outfitPlanning,
            description: context.l10n.planYourLooksAhead,
            showPlus: true,
          ),
          SubscriptionPointWidget(
            title: context.l10n.outfitCreation,
            description: context.l10n.mixAndMatchYourWardrobe,
            showPlus: true,
          ),
          SubscriptionPointWidget(
            title: context.l10n.bestAIModel,
            description: context.l10n.getMostAccuratePersonalized,
            showPlus: false,
          ),
          SubscriptionPointWidget(
            title: context.l10n.adFreeExperience,
            description: context.l10n.enjoyUninterrupted,
            showPlus: false,
          ),
          SubscriptionPointWidget(
            title: context.l10n.childsProfile,
            description: context.l10n.tailorAppYourChild,
            showPlus: false,
          ),
        ],
      ),
    );
  }
}
