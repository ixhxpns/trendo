import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:trendo/src/constants/general_constants.dart';
import 'package:trendo/src/domain/models/entities/filter_button_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_item_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_occasion_entity.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/occasions/bottom_sheet_occasions_widget.dart';
import 'package:trendo/src/ui/widgets/outlined_arrow_button/outlined_arrow_button_widget.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/wardrobe/items/wardrobe_items_widget.dart';

final class WardrobeOutfitCreationWidget extends StatelessWidget {
  const WardrobeOutfitCreationWidget({
    super.key,
    required this.occasions,
    required this.items,
    required this.categoryFilterButtons,
    required this.onItemsFilter,
    required this.onItemSelect,
    required this.onOccasionSelect,
    this.selectedItems = const [],
    this.selectedOccasion,
    this.selectedDate,
  });

  final List<WardrobeOccasionEntity> occasions;
  final List<FilterButtonEntity> categoryFilterButtons;
  final List<WardrobeItemEntity>? items;
  final List<int> selectedItems;
  final DateTime? selectedDate;
  final WardrobeOccasionEntity? selectedOccasion;
  final void Function(int categoryId) onItemsFilter;
  final void Function(int itemId) onItemSelect;
  final void Function(int occasionId) onOccasionSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: CustomLayoutPadding.defaultScreenPadding.copyWith(top: 24, bottom: 0),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Text(
                      context.l10n.occasion,
                      style: Theme.of(context).extension<CustomTextThemeExtension>()?.defaultLabelStyle,
                    ),
                    OutlinedArrowButtonWidget(
                      onTap: () => OverlayService.showBottomSheet<int>(context: context, children: [
                        Expanded(
                          child: BottomSheetOccasionsWidget(
                            occasions: occasions,
                            initialValue: selectedOccasion?.id,
                          ),
                        ),
                      ]).then((id) {
                        if (id != null) {
                          onOccasionSelect(id);
                        }
                      }),
                      icon: selectedOccasion != null
                          ? SvgPicture.network(
                              selectedOccasion!.image,
                              fit: BoxFit.cover,
                              width: 18,
                              height: 18,
                              colorFilter: const ColorFilter.mode(AppColors.onyx, BlendMode.srcIn),
                            )
                          : const SizedBox.shrink(),
                      text: selectedOccasion?.name ?? '',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Text(
                      context.l10n.specificDate,
                      style: Theme.of(context).extension<CustomTextThemeExtension>()?.defaultLabelStyle,
                    ),
                    OutlinedArrowButtonWidget(
                      onTap: () {},
                      icon: SvgPicture.asset(AppIcons.calendar),
                      text: selectedDate == null ? context.l10n.noDate : DateFormat(GeneralConstants.defaultDateFormat).format(selectedDate!),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: items != null
              ? WardrobeItemsWidget(
                  onSelectItem: onItemSelect,
                  onFilterItems: onItemsFilter,
                  selectedItems: selectedItems,
                  items: items!,
                  categoryFilterButtons: categoryFilterButtons,
                  showItemCheckbox: true,
                )
              : const ProgressLoaderWidget(),
        ),
      ],
    );
  }
}
