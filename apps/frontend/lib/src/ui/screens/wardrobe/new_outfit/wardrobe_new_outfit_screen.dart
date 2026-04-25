import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_state.dart';
import 'package:trendo/src/domain/models/entities/filter_button_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_outfit_draft_entity.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/mixins/wardrobe_mixin.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/ui/widgets/wardrobe/outfit_creation/wardrobe_outfit_creation_widget.dart';

final class WardrobeNewOutfitScreen extends StatelessWidget with WardrobeMixin {
  WardrobeNewOutfitScreen({super.key, this.itemId, int? date}) : _date = date != null ? DateTime.fromMillisecondsSinceEpoch(date) : null;

  final int? itemId;
  final DateTime? _date;

  Future<void> _prepareWardrobeOutfitDraft(BuildContext context, List<int> selectedItems, String fullHeightPhoto) async {
    final draft = WardrobeOutfitDraftEntity(occasionId: context.read<WardrobeCubit>().state.selectedOutfitOccasion!.id, items: selectedItems);
    context.read<WardrobeCubit>().initOutfitDetailsScreenState(draft, fullHeightPhoto);
    if (_date != null) {
      context.pushReplacementNamed(AppRouterLinks.wardrobeOutfitDetails.name, queryParameters: {'date': _date.millisecondsSinceEpoch.toString()});
    } else {
      context.pushReplacementNamed(AppRouterLinks.wardrobeOutfitDetails.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.read<WardrobeCubit>().initNewOutfitScreenState(selectedItemId: itemId);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.newOutfit),
      ),
      body: BlocBuilder<WardrobeCubit, WardrobeState>(
        builder: (context, state) {
          final filterButtons = state.profileItemCategories.map((category) => FilterButtonEntity(id: category.id, label: category.name)).toList();
          filterButtons.insert(0, FilterButtonEntity(id: 0, label: context.l10n.allItems));
          return WardrobeOutfitCreationWidget(
            occasions: state.allOccasions,
            items: state.temporaryProfileItems?.items ?? const [],
            categoryFilterButtons: filterButtons,
            selectedItems: state.selectedProfileItems,
            selectedOccasion: state.selectedOutfitOccasion,
            selectedDate: _date,
            onItemsFilter: (filterId) => context.read<WardrobeCubit>().getTemporaryProfileItems(filterId: filterId),
            onItemSelect: (id) => context.read<WardrobeCubit>().selectItem(id: id, isProfile: true),
            onOccasionSelect: (occasionId) => context.read<WardrobeCubit>().selectOccasion(occasionId),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: BlocBuilder<WardrobeCubit, WardrobeState>(
            buildWhen: (previous, current) =>
                previous.selectedProfileItems != current.selectedProfileItems ||
                previous.selectedOutfitOccasion != current.selectedOutfitOccasion ||
                previous.temporaryProfileItems != current.temporaryProfileItems,
            builder: (context, state) {
              return Column(
                spacing: 8,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                    onPressed: state.selectedProfileItems.isEmpty
                        ? null
                        : () => checkProfileFullHeightPhoto(
                              context,
                              (photo) => _prepareWardrobeOutfitDraft(context, state.selectedProfileItems, photo),
                            ),
                    child: Text(state.selectedProfileItems.isEmpty ? context.l10n.chooseItemsToContinue : context.l10n.addNewItems(state.selectedProfileItems.length)),
                  ),
                  TextButton(
                    onPressed: state.temporaryProfileItems != null && state.temporaryProfileItems!.items.isNotEmpty
                        ? () => checkProfileFullHeightPhoto(
                              context,
                              (photo) => _prepareWardrobeOutfitDraft(context, [], photo),
                            )
                        : null,
                    child: Text(context.l10n.useWholeWardrobe),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
