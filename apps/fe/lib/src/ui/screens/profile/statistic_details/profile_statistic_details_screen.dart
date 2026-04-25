import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_state.dart';
import 'package:trendo/src/constants/general_constants.dart';
import 'package:trendo/src/domain/models/entities/filter_button_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_statistics_entity.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/ui/widgets/donut_chart/donut_chart_widget.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/wardrobe/items/wardrobe_items_widget.dart';

final class ProfileStatisticDetailsScreen extends StatelessWidget {
  const ProfileStatisticDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<WardrobeCubit>().initProfileStatisticDetailsScreenState();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.allClothes),
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BlocSelector<ProfileCubit, ProfileState, ProfileStatisticsEntity?>(
                selector: (state) => state.statistics,
                builder: (context, statistics) {
                  if (statistics != null) {
                    final percents = statistics.categories.categories.map((category) => category.percent / 100).toList();
                    return DonutChartWidget(
                      percents: percents,
                      percentsColors: GeneralConstants.statisticColors,
                      size: 160,
                      strokeWidth: 12,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            statistics.categories.total.toString(),
                        style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionScreenHeader,
                          ),
                          Text(
                            statistics.categories.total > 1 ? 'items' : 'item',
                            style: Theme.of(context).extension<CustomTextThemeExtension>()?.middleTitle,
                          ),
                        ],
                      ),
                    );
                  }
                  return const ProgressLoaderWidget();
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          BlocSelector<ProfileCubit, ProfileState, ProfileStatisticsEntity?>(
            selector: (state) => state.statistics,
            builder: (context, statistics) {
              if (statistics != null) {
                final List<Widget> categoryWidgets = statistics.categories.categories
                    .map((category) => _StatisticCategoryDetailsWidget(
                          color: GeneralConstants.statisticColors[statistics.categories.categories.indexOf(category)],
                          categoryName: category.name,
                          count: category.count.toString(),
                          percent: category.percent,
                        ))
                    .toList();
                return Wrap(
                  spacing: 8,
                  runSpacing: 12,
                  children: categoryWidgets,
                );
              }
              return const SizedBox();
            },
          ),
          Expanded(
            child: BlocBuilder<WardrobeCubit, WardrobeState>(
              buildWhen: (previous, current) => previous.temporaryProfileItems != current.temporaryProfileItems || previous.profileItemCategories != current.profileItemCategories,
              builder: (context, state) {
                final filterButtons = state.profileItemCategories.map((category) => FilterButtonEntity(id: category.id, label: category.name)).toList();
                filterButtons.insert(0, FilterButtonEntity(id: 0, label: context.l10n.allItems));
                return WardrobeItemsWidget(
                  onFilterItems: (filterId) => context.read<WardrobeCubit>().getTemporaryProfileItems(filterId: filterId),
                  items: state.temporaryProfileItems?.items ?? const [],
                  categoryFilterButtons: filterButtons,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

final class _StatisticCategoryDetailsWidget extends StatelessWidget {
  const _StatisticCategoryDetailsWidget({

    required this.color,
    required this.categoryName,
    required this.count,
    required this.percent,
  });

  final Color color;
  final String categoryName;
  final String count;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width / 2 - 20,
      child: Row(
        spacing: 8,
        children: [
          ClipOval(
            child: SizedBox(
              width: 8,
              height: 8,
              child: ColoredBox(color: color),
            ),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: '$categoryName: ',
                style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoDescription,
                children: [
                  TextSpan(
                    text: count,

                    style:  TextStyle(color:Theme.of(context).extension<IconColorsThemeExtension>()?.darkBlueLightOnyx/* AppColors.onyx*/),
                    children: [
                      TextSpan(
                        text: ' ($percent%)',

                        style: const TextStyle(color: AppColors.gray),
                      ),
                    ],
                  ),
                ],
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}
