import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_cubit.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_state.dart';
import 'package:trendo/src/bloc/shopping/shopping_cubit.dart';
import 'package:trendo/src/bloc/shopping/shopping_state.dart';
import 'package:trendo/src/domain/models/dtos/inspiration_dto.dart';
import 'package:trendo/src/domain/models/entities/shopping_product_entity.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/inspiration/inspiration_overview_image.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/shopping/shopping_item_card_widget.dart';

final class SavedShoppingInspirationScreen extends StatelessWidget {
  SavedShoppingInspirationScreen({super.key, int? initialIndex = 0}) : _initialIndex = initialIndex != null && [0, 1].contains(initialIndex) ? initialIndex : 0;

  final int _initialIndex;

  @override
  Widget build(BuildContext context) {
    context.read<ShoppingCubit>().getFavouriteProducts();
    context.read<InspirationCubit>().getSavedInspirations();
    return DefaultTabController(
      length: 2,
      initialIndex: _initialIndex,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.saved),
          bottom: TabBar(
            padding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultScreenPadding.left),
            tabs: [
              Tab(child: Text(context.l10n.shopping)),
              Tab(child: Text(context.l10n.inspiration)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            BlocSelector<ShoppingCubit, ShoppingState, List<ShoppingProductEntity>>(
              selector: (state) => state.favouriteProducts,
              builder: (context, products) => GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 0.8,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                padding: CustomLayoutPadding.defaultScreenPadding.copyWith(top: 24),
                children: products
                    .map(
                      (product) => ShoppingItemCardWidget(
                        product: product,
                        onFavouriteChanged: (_) => context.read<ShoppingCubit>().removeFavouriteProduct(product.id!),
                      ),
                    )
                    .toList(),
              ),
            ),
            BlocBuilder<InspirationCubit, InspirationState>(
              buildWhen: (previous, current) =>
                  previous.savedInspirations != current.savedInspirations || previous.gettingSavedImagesStatus != current.gettingSavedImagesStatus,
              builder: (context, state) {
                if (state.gettingSavedImagesStatus == GeneralStatus.success) {
                  return SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.only(top: 24, left: 16, right: 16),
                      child: StaggeredGrid.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        children: state.savedInspirations
                            .map((e) => InspirationOverviewImage(
                                  inspirationItem: InspirationDto(
                                    image: e.image,
                                    id: e.id,
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                  );
                } else {
                  return const ProgressLoaderWidget();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
