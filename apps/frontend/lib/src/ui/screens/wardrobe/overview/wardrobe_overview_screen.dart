import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trendo/src/bloc/subscriptions/subscriptions_cubit.dart';
import 'package:trendo/src/bloc/subscriptions/subscriptions_state.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_state.dart';
import 'package:trendo/src/domain/models/entities/filter_button_entity.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/wardrobe/items/wardrobe_items_widget.dart';
import 'package:trendo/src/ui/widgets/wardrobe/outfits/wardrobe_outfits_widget.dart';

final class WardrobeOverviewScreen extends StatelessWidget {
  const WardrobeOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<WardrobeCubit>().initWardrobeOverviewScreenState();
    return BlocListener<SubscriptionsCubit, SubscriptionsState>(
      listenWhen: (previous, current) => previous.subscriptionPurchasingStatus != current.subscriptionPurchasingStatus,
      listener: (context, state) {
        if (state.subscriptionPurchasingStatus == GeneralStatus.success) {
          context.read<WardrobeCubit>().getProfileItems();
        }
      },
      child: DefaultTabController(
        length: 2,
        initialIndex: 0,
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 0,
            bottom: TabBar(
              padding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultScreenLargePadding.left),
              tabs: [
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      Text(context.l10n.items),
                      Chip(
                        label: BlocSelector<WardrobeCubit, WardrobeState, String>(
                          selector: (state) => state.profileItems != null && state.maxProfileItems > 0 ? '${state.profileItems!.itemsCount} / ${state.maxProfileItems}' : '',
                          builder: (context, statistic) => Text(statistic),
                        ),
                        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.gray),
                        backgroundColor: Theme.of(context).brightness == Brightness.light ? AppColors.flashWhite : AppColors.darkBlue400,
                        labelPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                        padding: EdgeInsets.zero,
                        visualDensity: const VisualDensity(vertical: -4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      )
                    ],
                  ),
                ),
                Tab(child: Text(context.l10n.outfits)),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              ColoredBox(
                color: Theme.of(context).brightness == Brightness.light ? AppColors.seaSalt : AppColors.dark2500,
                child: BlocBuilder<WardrobeCubit, WardrobeState>(
                  buildWhen: (previous, current) => previous.profileItems != current.profileItems || previous.profileItemCategories != current.profileItemCategories,
                  builder: (context, state) {
                    if (state.profileItems != null) {
                      final filterButtons = state.profileItemCategories.map((category) => FilterButtonEntity(id: category.id, label: category.name)).toList();
                      filterButtons.insert(0, FilterButtonEntity(id: 0, label: context.l10n.allItems));
                      return WardrobeItemsWidget.withAddItem(
                        keepWidgetState: true,
                        categoryFilterButtons: filterButtons,
                        items: state.profileItems!.items,
                        onFilterItems: (filterId) => context.read<WardrobeCubit>().getProfileItems(filterId: filterId),
                      );
                    }
                    return const ProgressLoaderWidget();
                  },
                ),
              ),
              BlocBuilder<WardrobeCubit, WardrobeState>(
                buildWhen: (previous, current) => previous.profileOccasions != current.profileOccasions || previous.profileOutfits != current.profileOutfits,
                builder: (context, state) {
                  if (state.profileOutfits != null) {
                    final filterButtons = state.profileOccasions.map((occasion) => FilterButtonEntity(id: occasion.id, label: occasion.name)).toList();
                    filterButtons.insert(0, FilterButtonEntity(id: 0, label: context.l10n.allOutfits));
                    return WardrobeOutfitsWidget.withAddOutfit(
                      keepWidgetState: true,
                      occasionFilterButtons: filterButtons,
                      outfits: state.profileOutfits!.items,
                      onFilterOutfits: (filterId) => context.read<WardrobeCubit>().getOutfits(filterId: filterId),
                    );
                  }
                  return const ProgressLoaderWidget();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
