import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/domain/models/entities/filter_button_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_outfit_draft_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_outfit_entity.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/mixins/gender_mixin.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/ui/widgets/filter_buttons/filter_buttons_widget.dart';
import 'package:trendo/src/ui/widgets/wardrobe/outfit_card/wardrobe_outfit_card_widget.dart';

final class WardrobeOutfitsWidget extends StatefulWidget {
  const WardrobeOutfitsWidget({
    super.key,
    required List<FilterButtonEntity> occasionFilterButtons,
    required List<WardrobeOutfitEntity> outfits,
    required this.onFilterOutfits,
    this.onSelectOutfit,
    int? selectedOutfitId,
    bool keepWidgetState = false,
    bool showRadioButton = false,
  })  : _occasionFilterButtons = occasionFilterButtons,
        _outfits = outfits,
        _selectedOutfitId = selectedOutfitId,
        _keepWidgetState = keepWidgetState,
        _showRadioButton = showRadioButton,
        _canAddNewOutfit = false;

  const WardrobeOutfitsWidget.withAddOutfit({
    super.key,
    required List<FilterButtonEntity> occasionFilterButtons,
    required List<WardrobeOutfitEntity> outfits,
    required this.onFilterOutfits,
    bool keepWidgetState = false,
  })  : _occasionFilterButtons = occasionFilterButtons,
        _outfits = outfits,
        _selectedOutfitId = null,
        _keepWidgetState = keepWidgetState,
        _showRadioButton = false,
        _canAddNewOutfit = true,
        onSelectOutfit = null;

  final bool _canAddNewOutfit;
  final bool _keepWidgetState;
  final bool _showRadioButton;
  final List<FilterButtonEntity> _occasionFilterButtons;
  final List<WardrobeOutfitEntity> _outfits;
  final int? _selectedOutfitId;
  final void Function(int filterId) onFilterOutfits;
  final void Function(int outfitId)? onSelectOutfit;

  @override
  State<WardrobeOutfitsWidget> createState() => _WardrobeOutfitsWidgetState();
}

final class _WardrobeOutfitsWidgetState extends State<WardrobeOutfitsWidget> with AutomaticKeepAliveClientMixin, GenderMixin {
  @override
  bool get wantKeepAlive => widget._keepWidgetState;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final String gender = context.read<ProfileCubit>().state.currentProfile!.gender;
    final List<Widget> outfitWidgets = widget._outfits.map((outfit) {
      final Widget outfitChild = Image(image: outfit.image != null ? NetworkImage(outfit.image!) : AssetImage(getMannikinByGender(gender)), fit: BoxFit.cover);
      return widget._showRadioButton
          ? WardrobeOutfitCardWidget.withCheckbox(
              cardId: outfit.id,
              isSelected: widget._selectedOutfitId == outfit.id,
              onSelect: widget.onSelectOutfit,
              child: outfitChild,
            )
          : GestureDetector(
              onTap: () {
                final outfitDraft = WardrobeOutfitDraftEntity(
                  occasionId: outfit.occasion!.id,
                  items: outfit.items!.map((item) => item.id).toList(),
                  image: outfit.image,
                  outfitId: outfit.id,
                );
                context.read<WardrobeCubit>().initOutfitDetailsScreenState(outfitDraft, '');
                context.pushNamed(AppRouterLinks.wardrobeOutfitDetails.name);
              },
              child: WardrobeOutfitCardWidget(child: outfitChild),
            );
    }).toList();
    if (widget._canAddNewOutfit) {
      final Widget addOutfitCard = GestureDetector(
        onTap: () => context.pushNamed(AppRouterLinks.wardrobeNewOutfit.name),
        child: WardrobeOutfitCardWidget.onlyBorder(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                Icon(Icons.add_rounded,size: 32, color: Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightJet),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 40),
                  child: Text(
                    context.l10n.newOutfit,
                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.insightsSubHeader,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      outfitWidgets.insert(0, addOutfitCard);
    }

    return ColoredBox(
      color: Theme.of(context).brightness == Brightness.light?AppColors.seaSalt:AppColors.dark2500,
      child: Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FilterButtonsWidget(
              buttonList: widget._occasionFilterButtons,
              onSelected: widget.onFilterOutfits,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.count(
                scrollDirection: Axis.vertical,
                crossAxisCount: 3,
                primary: false,
                shrinkWrap: true,
                padding: const EdgeInsets.only(right: 24, bottom: 24, left: 24),
                childAspectRatio: 110 / 210,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: outfitWidgets,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
