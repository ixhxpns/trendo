import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/domain/models/entities/filter_button_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_item_entity.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/filter_buttons/filter_buttons_widget.dart';
import 'package:trendo/src/ui/widgets/wardrobe/item_card/wardrobe_item_card_widget.dart';

final class WardrobeItemsWidget extends StatefulWidget {
  const WardrobeItemsWidget({
    super.key,
    required List<FilterButtonEntity> categoryFilterButtons,
    required List<WardrobeItemEntity> items,
    required this.onFilterItems,
    this.onSelectItem,
    List<int> selectedItems = const [],
    bool showItemCheckbox = false,
    bool keepWidgetState = false,
  })  : _canAddNewItem = false,
        _showItemCheckbox = showItemCheckbox,
        _keepWidgetState = keepWidgetState,
        _selectedItems = selectedItems,
        _categoryFilterButtons = categoryFilterButtons,
        _items = items;

  const WardrobeItemsWidget.withAddItem({
    super.key,
    required List<FilterButtonEntity> categoryFilterButtons,
    required List<WardrobeItemEntity> items,
    required this.onFilterItems,
    bool keepWidgetState = false,
  })  : _canAddNewItem = true,
        _showItemCheckbox = false,
        _keepWidgetState = keepWidgetState,
        _selectedItems = const [],
        _categoryFilterButtons = categoryFilterButtons,
        _items = items,
        onSelectItem = null;

  final bool _canAddNewItem;
  final bool _showItemCheckbox;
  final bool _keepWidgetState;
  final List<int> _selectedItems;
  final List<FilterButtonEntity> _categoryFilterButtons;
  final List<WardrobeItemEntity> _items;
  final void Function(int itemId)? onSelectItem;
  final void Function(int filterId) onFilterItems;

  @override
  State<WardrobeItemsWidget> createState() => WardrobeItemsWidgetState();
}

final class WardrobeItemsWidgetState extends State<WardrobeItemsWidget> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => widget._keepWidgetState;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final List<Widget> itemWidgets = widget._items
        .map(
          (item) => widget._showItemCheckbox
              ? WardrobeItemCardWidget.withCheckbox(
                  cardId: item.id,
                  isSelected: widget._selectedItems.contains(item.id),
                  onSelect: widget.onSelectItem,
                  child: Image(image: NetworkImage(item.image), fit: BoxFit.cover),
                )
              : GestureDetector(
                  onTap: () => context.goNamed(AppRouterLinks.wardrobeItemDetails.name, pathParameters: {'id': item.id.toString()}),
                  child: WardrobeItemCardWidget(child: Image(image: NetworkImage(item.image), fit: BoxFit.cover)),
                ),
        )
        .toList();
    if (widget._canAddNewItem) {
      final Widget addItemCard = GestureDetector(
        onTap: () => context.pushNamed(AppRouterLinks.wardrobeNewItem.name),
        child: WardrobeItemCardWidget.onlyBorder(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                const Icon(Icons.add_rounded, color: AppColors.jet, size: 32),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 40),
                  child: Text(
                    context.l10n.newItem,
                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.insightsSubHeader,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      itemWidgets.insert(0, addItemCard);
    }

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilterButtonsWidget(
            buttonList: widget._categoryFilterButtons,
            onSelected: (selectedButtonId) {
              widget.onFilterItems(selectedButtonId);
            },
          ),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.count(
              scrollDirection: Axis.vertical,
              crossAxisCount: 3,
              primary: false,
              shrinkWrap: true,
              padding: CustomLayoutPadding.defaultScreenPadding.copyWith(top: 0),
              childAspectRatio: 1,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: itemWidgets,
            ),
          ),
        ],
      ),
    );
  }
}
