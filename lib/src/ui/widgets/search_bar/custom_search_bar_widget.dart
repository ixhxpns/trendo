import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/shopping/shopping_cubit.dart';
import 'package:trendo/src/bloc/shopping/shopping_state.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';

final class CustomSearchBarWidget extends StatefulWidget {
  const CustomSearchBarWidget({super.key, required this.searchController, required this.onSearch, this.showSuggestions = false, this.hintMessage});

  final bool showSuggestions;
  final TextEditingController searchController;
  final String? hintMessage;
  final void Function(String query) onSearch;

  @override
  State<CustomSearchBarWidget> createState() => _CustomSearchBarWidgetState();
}

final class _CustomSearchBarWidgetState extends State<CustomSearchBarWidget> {

  Future<void> _openSearchScreen(BuildContext context) async {
    final searchResult = await Navigator.of(context).push<String>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (context, animation, secondaryAnimation) => _FullscreenSearchViewWidget(initialText: widget.searchController.text),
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
    if (searchResult != null) {
      widget.searchController.text = searchResult;
      widget.onSearch(searchResult);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.showSuggestions ? () => _openSearchScreen(context) : null,
      child: TextField(
        controller: widget.searchController,
        decoration: InputDecoration(
          hintText: widget.hintMessage ?? context.l10n.search,
          hintStyle: Theme.of(context).extension<CustomTextThemeExtension>()?.hintSearch,
        ),
        textInputAction: TextInputAction.search,
        keyboardType: TextInputType.text,
        onSubmitted: widget.onSearch,
        style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointDescription,
        enabled: !widget.showSuggestions,
      ),
    );
  }
}

final class _FullscreenSearchViewWidget extends StatefulWidget {
  const _FullscreenSearchViewWidget({this.initialText = ''});

  final String initialText;

  @override
  State<_FullscreenSearchViewWidget> createState() => _FullscreenSearchViewWidgetState();
}

class _FullscreenSearchViewWidgetState extends State<_FullscreenSearchViewWidget> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialText;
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
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: context.read<ShoppingCubit>().getSearchSuggestions,
                  decoration: InputDecoration(
                    hintText: context.l10n.search,
                    hintStyle: Theme.of(context).extension<CustomTextThemeExtension>()?.hintSearch,
                  ),
                  textInputAction: TextInputAction.search,
                  keyboardType: TextInputType.text,
                  autofocus: true,
                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointDescription,
                ),
              ),
              TextButton(
                onPressed: () {
                  context.pop();
                },
                child: Text(context.l10n.cancel),
              ),
            ],
          ),
        ),
      ),
      body: BlocBuilder<ShoppingCubit, ShoppingState>(
        builder: (context, state) {
          if (state.suggestedSearchCategories.isNotEmpty) {
            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              children: [
                Padding(
                  padding: CustomLayoutPadding.defaultScreenPadding.copyWith(bottom: 16),
                  child: Text(
                    context.l10n.suggestions,
                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.profileInsightsSectionTitleStyle,
                  ),
                ),
                ...state.suggestedSearchCategories.map(
                  (category) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Divider(height: 1, thickness: 1, color: AppColors.flashWhite),
                      ListTile(
                        title: Text(category.name),
                        trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.onyx, size: 20),
                        contentPadding: CustomLayoutPadding.defaultBottomSheetChildPadding,
                        visualDensity: VisualDensity.compact,
                        onTap: () {
                          _searchController.text = category.name;
                          context.pop(category.name);
                          context.read<ShoppingCubit>().getSearchSuggestions(category.name);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
          return const _NothingFoundWidget();
        },
      ),
      // bottomNavigationBar: Padding(
      //   padding: CustomLayoutTheme.defaultScreenPadding.copyWith(bottom: 16),
      //   child: Column(
      //     mainAxisSize: MainAxisSize.min,
      //     crossAxisAlignment: CrossAxisAlignment.start,
      //     children: [
      //       RichText(
      //         text: TextSpan(
      //           text: '${context.l10n.hint}: ',
      //           style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.night),
      //           children: [
      //             TextSpan(
      //               text: context.l10n.youCanSearchByImage,
      //               style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.gray),
      //             )
      //           ],
      //         ),
      //       ),
      //       const SizedBox(height: 12),
      //       Row(
      //         spacing: 10,
      //         children: [
      //           Expanded(
      //             child: FilledButton.icon(
      //               onPressed: () {},
      //               style: FilledButton.styleFrom(
      //                 backgroundColor: AppColors.flashWhite,
      //               ),
      //               icon: SvgPicture.asset(AppIcons.image),
      //               label: Text(
      //                 context.l10n.gallery,
      //                 style: CustomTextTheme.defaultButtonTextStyle.copyWith(color: AppColors.night),
      //               ),
      //             ),
      //           ),
      //           Expanded(
      //             child: FilledButton.icon(
      //               onPressed: () => {},
      //               style: FilledButton.styleFrom(
      //                 backgroundColor: AppColors.flashWhite,
      //               ),
      //               icon: SvgPicture.asset(AppIcons.camera),
      //               label: Text(
      //                 context.l10n.photo,
      //                 style: CustomTextTheme.defaultButtonTextStyle.copyWith(color: AppColors.night),
      //               ),
      //             ),
      //           ),
      //         ],
      //       ),
      //     ],
      //   ),
      // ),
    );
  }
}

final class _NothingFoundWidget extends StatelessWidget {
  const _NothingFoundWidget();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(AppIcons.eyes),
            const SizedBox(height: 16),
            Text(
              context.l10n.couldntFindMatch,
              style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointTitle,
            ),
            Text(
              context.l10n.butStyleIsAboutDiscovery,
              style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistDescription,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
