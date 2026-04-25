import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/domain/models/entities/shopping_product_entity.dart';
import 'package:trendo/src/domain/services/url_launcher_service.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';

final class ShoppingItemCardWidget extends StatelessWidget {
  const ShoppingItemCardWidget({
    super.key,
    required this.product,
    required this.onFavouriteChanged,
  });

  final ShoppingProductEntity product;
  final void Function(bool isFavourite) onFavouriteChanged;

  Future<void> _openFullscreenImage(BuildContext context, String image) async {
    await Navigator.of(context).push<void>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (context, animation, secondaryAnimation) => _FullscreenShoppingItemImageWidget(image: image),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => UrlLauncherService.openUrlInExternalApp(Uri.parse(product.link!)),
      onLongPress: () {
        if (product.photo != null) {
          _openFullscreenImage(context, product.photo!);
        }
      },
      child: Container(
        width: 150,
        height: 220,
        decoration: BoxDecoration(
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Theme.of(context).extension<IconColorsThemeExtension>()!.darkBlue400LightWhite!, // AppColors.flashWhite,
            style: BorderStyle.solid,
            width: 1,
          ),
          color: Theme.of(context).brightness == Brightness.light ? AppColors.white : AppColors.dark2400, //AppColors.white,
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 132,
              decoration: BoxDecoration(
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)),
                color: Theme.of(context).brightness == Brightness.light ? AppColors.flashWhite : AppColors.lightBlue300,
              ),
              clipBehavior: Clip.hardEdge,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  product.photo != null ? Image.network(product.photo!, fit: BoxFit.contain) : const SizedBox.expand(),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () => onFavouriteChanged(product.isFavourite),
                      child: SizedBox(
                        width: 32,
                        height: 32,
                        child: Icon(
                          product.isFavourite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: product.isFavourite ? AppColors.red : AppColors.silver,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.brand ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.blue,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      product.title ?? '',
                      style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoHeader,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      product.price ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Theme.of(context).extension<IconColorsThemeExtension>()?.darkLight500LightJet,
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

final class _FullscreenShoppingItemImageWidget extends StatelessWidget {
  const _FullscreenShoppingItemImageWidget({required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              onVerticalDragUpdate: (_) => context.pop(),
              child: Image.network(image, fit: BoxFit.contain),
            ),
            Positioned(
              top: 24,
              right: 16,
              child: GestureDetector(
                onTap: () => context.pop(),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.close,
                    color: AppColors.silver,
                    size: 32,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
