import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/shopping/shopping_cubit.dart';
import 'package:trendo/src/bloc/shopping/shopping_state.dart';
import 'package:trendo/src/domain/models/dtos/shopping_dto.dart';
import 'package:trendo/src/domain/models/entities/shopping_product_entity.dart';
import 'package:trendo/src/domain/models/entities/shopping_section_entity.dart';
import 'package:trendo/src/enums/data_source_enum.dart';
import 'package:trendo/src/helpers/mixins/gender_mixin.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/divider/settings_divider.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/refresh_indicator/refresh_indicator_widget.dart';
import 'package:trendo/src/ui/widgets/search_bar/custom_search_bar_widget.dart';
import 'package:trendo/src/ui/widgets/shopping/shopping_item_card_widget.dart';

final class ShoppingOverviewScreen extends StatefulWidget {
  const ShoppingOverviewScreen({super.key});

  @override
  State<ShoppingOverviewScreen> createState() => _ShoppingOverviewScreenState();
}

final class _ShoppingOverviewScreenState extends State<ShoppingOverviewScreen> with GenderMixin {
  final _searchController = TextEditingController();

  Future<void> _getShoppingItems(BuildContext context, bool refresh) async {
    final profile = context.read<ProfileCubit>().state.currentProfile;
    if (refresh) {
      await context.read<ShoppingCubit>().getProductSections(gender: parseGenderString(profile!.gender), getFrom: DataSource.server);
    } else {
      await context.read<ShoppingCubit>().initShoppingOverviewState(parseGenderString(profile!.gender));
    }
  }

  void _goToProducts(BuildContext context, String category, String gender) {
    final params = ShoppingDto(category: category, limit: 52, gender: parseGenderString(gender));
    context.read<ShoppingCubit>().filterParams = params;
    context.read<ShoppingCubit>().priceFilterValue = RangeValues(0, 0);
    context.read<ShoppingCubit>().getProductsByParams();
    context.pushNamed(AppRouterLinks.shoppingCategory.name);
  }

  @override
  void initState() {
    super.initState();
    _getShoppingItems(context, false);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const SizedBox(),
        leadingWidth: 0,
        titleSpacing: 0,
        title: Padding(
          padding: CustomLayoutPadding.defaultScreenPadding.copyWith(bottom: 0, top: 0),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: CustomSearchBarWidget(
                  searchController: _searchController,
                  showSuggestions: true,
                  onSearch: (query) => _goToProducts(context, query, context.read<ProfileCubit>().state.currentProfile!.gender),
                ),
              ),
              IconButton.outlined(
                onPressed: () => context.pushNamed(AppRouterLinks.savedShoppingInspiration.name),
                icon: Icon(Icons.favorite_border_rounded, color: Theme.of(context).extension<IconColorsThemeExtension>()?.darkBlue300LightOnyx),
                style: IconButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  minimumSize: const Size(44, 44),
                  side: BorderSide(style: BorderStyle.solid, color: Theme.of(context).extension<IconColorsThemeExtension>()!.darkBlue400LightWhite!, width: 1),
                ),
              )
            ],
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ColoredBox(
            color: Theme.of(context).brightness == Brightness.light ? AppColors.white : AppColors.dark2500,
            child: const SizedBox(height: 16, width: double.infinity),
          ),
          SettingsDivider(),
          Expanded(
            child: ColoredBox(
              color: Theme.of(context).brightness == Brightness.light ? AppColors.seaSalt : AppColors.dark2500,
              child: BlocSelector<ShoppingCubit, ShoppingState, List<ShoppingSectionEntity>>(
                selector: (state) => state.mainSections,
                builder: (context, sections) => CustomRefreshIndicatorWidget(
                  onRefresh: () async => await _getShoppingItems(context, true),
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    itemCount: sections.length,
                    addAutomaticKeepAlives: false,
                    addRepaintBoundaries: false,
                    itemBuilder: (context, index) {
                      return _ScrollableItemSectionWidget(
                        key: ValueKey(sections[index].title),
                        section: sections[index],
                        onSectionTap: () => _goToProducts(context, sections[index].title, context.read<ProfileCubit>().state.currentProfile!.gender),
                        onFavouriteChanged: (product, isFavourite) {
                          if (isFavourite) {
                            if (product.id != null) {
                              context.read<ShoppingCubit>().removeFavouriteProduct(product.id!);
                            }
                          } else {
                            context.read<ShoppingCubit>().addFavouriteProduct(product);
                          }
                        },
                      );
                    },
                    separatorBuilder: (context, index) => const SizedBox(height: 24),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _ScrollableItemSectionWidget extends StatelessWidget {
  const _ScrollableItemSectionWidget({
    super.key,
    required this.section,
    required this.onSectionTap,
    required this.onFavouriteChanged,
  });

  final ShoppingSectionEntity section;
  final VoidCallback onSectionTap;
  final void Function(ShoppingProductEntity product, bool isFavourite) onFavouriteChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultScreenPadding.left),
          title: Text(section.title),
          titleTextStyle: Theme.of(context).extension<CustomTextThemeExtension>()?.smallTitle,
          subtitle: section.subtitle != null
              ? Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(section.subtitle ?? ''),
                )
              : null,
          subtitleTextStyle: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistDescription,
          trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.onyx, size: 20),
          visualDensity: VisualDensity.compact,
          onTap: section.products != null ? onSectionTap : null,
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 220,
          child: section.products != null
              ? ListView.separated(
                  itemCount: section.products!.length,
                  scrollDirection: Axis.horizontal,
                  primary: false,
                  padding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultScreenPadding.left),
                  itemBuilder: (context, index) {
                    final product = section.products![index];
                    return product.title != null && product.link != null
                        ? ShoppingItemCardWidget(
                            product: section.products![index],
                            onFavouriteChanged: (isFavourite) => onFavouriteChanged(section.products![index], isFavourite),
                          )
                        : const SizedBox();
                  },
                  separatorBuilder: (context, index) {
                    final product = section.products![index];
                    return SizedBox(width: product.title != null && product.link != null ? 12 : 0);
                  },
                )
              : const ProgressLoaderWidget(),
        ),
      ],
    );
  }
}
