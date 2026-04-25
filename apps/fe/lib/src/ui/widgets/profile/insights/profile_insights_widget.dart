import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/constants/general_constants.dart';
import 'package:trendo/src/domain/models/entities/profile_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_statistics_entity.dart';
import 'package:trendo/src/domain/models/entities/statistic_categories_entity.dart';
import 'package:trendo/src/domain/models/entities/statistic_colors_entity.dart';
import 'package:trendo/src/domain/models/entities/statistic_occasions_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_item_entity.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/donut_chart/donut_chart_widget.dart';
import 'package:trendo/src/ui/widgets/refresh_indicator/refresh_indicator_widget.dart';

final class ProfileInsightsWidget extends StatefulWidget {
  const ProfileInsightsWidget({super.key, required this.statistics, required this.profile, required this.onRefresh, this.exploreCombinationFn});

  final ProfileStatisticsEntity statistics;
  final ProfileEntity profile;
  final Future<void> Function() onRefresh;
  final void Function(StatisticColorsEntity colors)? exploreCombinationFn;

  @override
  State<ProfileInsightsWidget> createState() => _ProfileInsightsWidgetState();
}

final class _ProfileInsightsWidgetState extends State<ProfileInsightsWidget> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return CustomRefreshIndicatorWidget(
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.only(top: 24),
        children: [
          widget.statistics.categories.categories.isNotEmpty ? _StatisticsSectionWidget(wardrobeCategories: widget.statistics.categories) : const SizedBox(),
          widget.statistics.colors.mostWornColor != null && widget.statistics.colors.favouriteColorRecently != null
              ? _ColorsSectionWidget(
                  colors: widget.statistics.colors,
                  exploreCombinationFn: widget.exploreCombinationFn,
                )
              : const SizedBox(),
          widget.profile.subscription == null
              ? _LockedSectionWidget(
                  sectionTitle: context.l10n.childsAccount,
                  title: context.l10n.createChildAccount,
                  description: context.l10n.discoverYourChildStyle,
                )
              : const SizedBox(),
          widget.statistics.occasions.mostWornOccasion != null && widget.statistics.occasions.leastWornOccasion != null
              ? _StylesSectionWidget(occasions: widget.statistics.occasions)
              : const SizedBox(),
          widget.statistics.wardrobeItems.mostWornItems.isNotEmpty
              ? _WearSectionWidget(title: context.l10n.whatYouWearMost, items: widget.statistics.wardrobeItems.mostWornItems)
              : const SizedBox(),
          widget.profile.subscription == null
              ? _LockedSectionWidget(
                  sectionTitle: context.l10n.betterAIModel,
                  title: context.l10n.unblockAllInsights,
                  description: context.l10n.getAccurateFashionRecommendations,
                )
              : const SizedBox(),
          widget.statistics.wardrobeItems.leastWornItems.isNotEmpty
              ? _WearSectionWidget(title: context.l10n.whatYouWearLeast, items: widget.statistics.wardrobeItems.leastWornItems)
              : const SizedBox(),
          widget.statistics.forgottenWardrobeItems.isNotEmpty ? _ForgottenWardrobeSectionWidget(items: widget.statistics.forgottenWardrobeItems) : const SizedBox(),
          widget.profile.subscription == null
              ? _LockedSectionWidget(
                  sectionTitle: context.l10n.noAds,
                  title: context.l10n.removeAds,
                  description: context.l10n.enjoyAdFreeExperience,
                )
              : const SizedBox(),
        ],
      ),
    );
  }
}

final BoxDecoration _insightsCardDecoration = BoxDecoration(
  color: AppColors.white,
  borderRadius: BorderRadius.circular(12),
  border: Border.all(color: AppColors.flashWhite, width: 1, style: BorderStyle.solid),
);

final BoxDecoration _darkInsightsCardDecoration = BoxDecoration(
  color: AppColors.dark2400,
  borderRadius: BorderRadius.circular(12),
);

final class _StatisticsSectionWidget extends StatelessWidget {
  const _StatisticsSectionWidget({required this.wardrobeCategories});

  final StatisticCategoriesEntity wardrobeCategories;

  @override
  Widget build(BuildContext context) {
    final percents = wardrobeCategories.categories.map((category) => category.percent / 100).toList();
    return GestureDetector(
      onTap: () => context.pushNamed(AppRouterLinks.profileStatisticDetails.name),
      child: Padding(
        padding: CustomLayoutPadding.defaultScreenPadding.copyWith(top: 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            Text(context.l10n.statistics, style: Theme.of(context).extension<CustomTextThemeExtension>()?.profileInsightsSectionTitleStyle),
            Container(
              decoration: Theme.of(context).brightness == Brightness.light ? _insightsCardDecoration : _darkInsightsCardDecoration,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  DonutChartWidget(
                    percents: percents,
                    percentsColors: GeneralConstants.statisticColors,
                    size: 100,
                    child: Text(
                      wardrobeCategories.total.toString(),
                      style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointTitle,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.allClothes,
                          style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistItemHeader,
                        ),
                        Text(
                          context.l10n.findOutMoreAboutYourItems,
                          style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistDescription,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, color: AppColors.jet),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _ColorsSectionWidget extends StatelessWidget {
  const _ColorsSectionWidget({required this.colors, this.exploreCombinationFn});

  final StatisticColorsEntity colors;
  final void Function(StatisticColorsEntity colors)? exploreCombinationFn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: CustomLayoutPadding.defaultScreenPadding.copyWith(top: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(context.l10n.colors, style: Theme.of(context).extension<CustomTextThemeExtension>()?.profileInsightsSectionTitleStyle),
          DecoratedBox(
            decoration: Theme.of(context).brightness == Brightness.light ? _insightsCardDecoration : _darkInsightsCardDecoration,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    spacing: 8,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 8,
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: ClipOval(child: ColoredBox(color: colors.mostWornColor!.color)),
                                ),
                                Text(
                                  colors.mostWornColor!.colorName,
                                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistItemHeader,
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 8,
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: ClipOval(child: ColoredBox(color: colors.favouriteColorRecently!.color)),
                                ),
                                Text(
                                  colors.favouriteColorRecently!.colorName,
                                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistItemHeader,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              context.l10n.mostWornColor,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistDescription,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              context.l10n.favouriteColorRecently,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistDescription,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, thickness: 1, color: AppColors.flashWhite),
                TextButton(
                  onPressed: () => exploreCombinationFn != null ? exploreCombinationFn!(colors) : null,
                  child: Text(
                    context.l10n.exploreCombinations,
                    style: const TextStyle(color: AppColors.blue),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _StylesSectionWidget extends StatelessWidget {
  const _StylesSectionWidget({required this.occasions});

  final StatisticOccasionsEntity occasions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: CustomLayoutPadding.defaultScreenPadding.copyWith(top: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(context.l10n.styles, style: Theme.of(context).extension<CustomTextThemeExtension>()?.profileInsightsSectionTitleStyle),
          Container(
            decoration: Theme.of(context).brightness == Brightness.light ? _insightsCardDecoration : _darkInsightsCardDecoration,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    spacing: 8,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 8,
                        children: [
                          SvgPicture.network(
                            occasions.mostWornOccasion!.icon,
                            width: 24,
                            height: 24,
                            colorFilter: ColorFilter.mode(Theme.of(context).brightness == Brightness.light ? AppColors.onyx : AppColors.white, BlendMode.srcIn),
                          ),
                          Text(
                            occasions.mostWornOccasion!.name,
                            style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistItemHeader,
                          ),
                        ],
                      ),
                      Text(
                        context.l10n.mostWornStyle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistDescription,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    spacing: 8,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 8,
                        children: [
                          SvgPicture.network(
                            occasions.leastWornOccasion!.icon,
                            width: 24,
                            height: 24,
                            colorFilter: ColorFilter.mode(Theme.of(context).brightness == Brightness.light ? AppColors.onyx : AppColors.white, BlendMode.srcIn),
                          ),
                          Text(
                            occasions.leastWornOccasion!.name,
                            style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistItemHeader,
                          ),
                        ],
                      ),
                      Text(
                        context.l10n.leastWornStyle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistDescription,
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _WearSectionWidget extends StatelessWidget {
  const _WearSectionWidget({required this.title, required this.items});

  final String title;
  final List<WardrobeItemEntity> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultScreenPadding.left),
            child: Text(title, style: Theme.of(context).extension<CustomTextThemeExtension>()?.profileInsightsSectionTitleStyle),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 200),
            child: ListView.separated(
              itemCount: items.length,
              shrinkWrap: true,
              primary: false,
              padding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultScreenPadding.left),
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final item = items[index];
                return Container(
                  decoration: Theme.of(context).brightness == Brightness.light ? _insightsCardDecoration : _darkInsightsCardDecoration,
                  clipBehavior: Clip.hardEdge,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 132,
                        height: 132,
                        child: ColoredBox(
                          color: AppColors.flashWhite,
                          child: Image.network(item.image, fit: BoxFit.cover),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: 12, top: 8, right: 12),
                        child: Column(
                          children: [
                            Text(
                              '${item.numberOfWears} wears',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.blue),
                            ),
                            Text(
                              item.name,
                              style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoHeader,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
              separatorBuilder: (context, index) => SizedBox(width: 10),
            ),
          ),
        ],
      ),
    );
  }
}

final class _ForgottenWardrobeSectionWidget extends StatelessWidget {
  const _ForgottenWardrobeSectionWidget({required this.items});

  final List<WardrobeItemEntity> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: CustomLayoutPadding.defaultScreenPadding.copyWith(top: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.l10n.forgottenWardrobe, style: Theme.of(context).extension<CustomTextThemeExtension>()?.profileInsightsSectionTitleStyle),
          Text(context.l10n.bringBackForgottenPieces, style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistDescription),
          const SizedBox(height: 16),
          SizedBox(
            height: 314,
            child: DecoratedBox(
              decoration: Theme.of(context).brightness == Brightness.light ? _insightsCardDecoration : _darkInsightsCardDecoration,
              child: ListView.separated(
                itemCount: items.length,
                shrinkWrap: true,
                primary: false,
                scrollDirection: Axis.vertical,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      spacing: 12,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 64,
                            height: 64,
                            child: ColoredBox(
                              color: AppColors.flashWhite,
                              child: Image.network(item.image, fit: BoxFit.cover),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.night),
                              ),
                              Text(
                                context.l10n.youHaventWornItIn60Days,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.onyx),
                              ),
                              const SizedBox(height: 8),
                              RichText(
                                text: TextSpan(
                                  text: context.l10n.createOutfitWithIt,
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () => context.pushNamed(AppRouterLinks.wardrobeNewOutfit.name, queryParameters: {'itemId': item.id.toString()}),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.blue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  );
                },
                separatorBuilder: (context, index) => Divider(height: 1, thickness: 1, color: AppColors.flashWhite),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _LockedSectionWidget extends StatelessWidget {
  const _LockedSectionWidget({
    required this.sectionTitle,
    required this.title,
    required this.description,
  });

  final String sectionTitle;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: CustomLayoutPadding.defaultScreenPadding.copyWith(top: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(sectionTitle, style: Theme.of(context).extension<CustomTextThemeExtension>()?.profileInsightsSectionTitleStyle),
              Chip(
                label: Row(
                  spacing: 4,
                  children: [
                    SvgPicture.asset(AppIcons.starFilled),
                    const Text('Pro', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.white)),
                  ],
                ),
                backgroundColor: AppColors.violet,
                visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
                labelPadding: EdgeInsets.symmetric(horizontal: 8),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ],
          ),
          Container(
            decoration: Theme.of(context).brightness == Brightness.light ? _insightsCardDecoration : _darkInsightsCardDecoration,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(AppImages.locked),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointDescription.copyWith(
                        fontSize: 18,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointDescription,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.pushNamed(AppRouterLinks.subscriptions.name),
                  style: FilledButton.styleFrom(backgroundColor: AppColors.violet),
                  child: Text(context.l10n.learnMore),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
