import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_cubit.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_state.dart';
import 'package:trendo/src/domain/models/dtos/inspiration_dto.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/data_source_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/refresh_indicator/refresh_indicator_widget.dart';
import 'package:trendo/src/ui/widgets/search_bar/custom_search_bar_widget.dart';

final class InspirationOverviewScreen extends StatefulWidget {
  const InspirationOverviewScreen({super.key});

  @override
  State<InspirationOverviewScreen> createState() => _InspirationOverviewScreenState();
}

final class _InspirationOverviewScreenState extends State<InspirationOverviewScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController(text: '');

  @override
  void initState() {
    super.initState();
    if ((context.read<InspirationCubit>().state.inspirationItems ?? []).isEmpty) {
      context.read<InspirationCubit>().getInspirationImages();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<InspirationCubit, InspirationState>(
      listenWhen: (previous, current) => previous.savingImageStatus != current.savingImageStatus,
      listener: (context, state) {
        if (state.savingImageStatus == GeneralStatus.success) {
          OverlayService.showToastNotification(title: 'Success', message: 'Image is saved', type: ToastificationType.success);
        }
      },
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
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
                      hintMessage: context.l10n.inspirationSearchPlaceholder,
                      onSearch: (query) {
                        if (query.isEmpty) {
                          context.read<InspirationCubit>().getInspirationImages();
                        } else {
                          context.read<InspirationCubit>().searchInspirationImages(query);
                        }
                      },
                    ),
                  ),
                  IconButton.outlined(
                    onPressed: () {
                      FocusManager.instance.primaryFocus?.unfocus();
                      context.pushNamed(AppRouterLinks.savedShoppingInspiration.name, queryParameters: {'index': '1'});
                    },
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
          body: BlocBuilder<InspirationCubit, InspirationState>(
            buildWhen: (previous, current) =>
                previous.inspirationItems != current.inspirationItems ||
                previous.gettingImagesStatus != current.gettingImagesStatus ||
                previous.additionalLoadStatus != current.additionalLoadStatus,
            builder: (context, state) {
              if (state.gettingImagesStatus == GeneralStatus.loading) {
                return const ProgressLoaderWidget();
              } else if ((state.inspirationItems ?? []).isEmpty || state.gettingImagesStatus == GeneralStatus.error) {
                return CustomRefreshIndicatorWidget(
                  onRefresh: () async => await context.read<InspirationCubit>().getInspirationImages(DataSource.server),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: 350,
                      width: MediaQuery.of(context).size.width,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 100),
                        child: Text(
                          context.l10n.somethingWentWrongTryLater,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).extension<CustomTextThemeExtension>()?.defaultLabelStyle,
                        ),
                      ),
                    ),
                  ),
                );
              } else {
                return CustomRefreshIndicatorWidget(
                  onRefresh: () async {
                    _searchController.clear();
                    await context.read<InspirationCubit>().getInspirationImages(DataSource.server);
                  },
                  child: GridView.builder(
                    padding: EdgeInsets.only(top: 24, left: 16, right: 16, bottom: 0),
                    shrinkWrap: true,
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    controller: _scrollController
                      ..addListener(() async {
                        if (_scrollController.position.atEdge) {
                          bool isTop = _scrollController.position.pixels == 0;
                          if (!isTop) {
                            context.read<InspirationCubit>().getNextImages(_searchController.text);
                          }
                        }
                      }),
                    itemCount: (state.inspirationItems?.length ?? 0) + (context.read<InspirationCubit>().state.additionalLoadStatus == GeneralStatus.loading ? 1 : 0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 3 / 4),
                    itemBuilder: (context, index) {
                      final items = state.inspirationItems ?? [];
                      final isLoadingIndicator = index == items.length && context.read<InspirationCubit>().state.additionalLoadStatus == GeneralStatus.loading;
                      if (isLoadingIndicator) {
                        return Container(
                          height: 240,
                          padding: EdgeInsets.only(bottom: 36),
                          child: const ProgressLoaderWidget(),
                        );
                      }
                      return _InspirationListItem(inspirationItem: items[index], key: '$index');
                    },
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }
}

final class _InspirationListItem extends StatelessWidget {
  const _InspirationListItem({required this.inspirationItem, key});

  final InspirationDto inspirationItem;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          child: GestureDetector(
            onTap: () {
              context.read<InspirationCubit>().setCurrentInspiration(inspirationItem);
              FocusManager.instance.primaryFocus?.unfocus();
              context.goNamed(AppRouterLinks.inspirationDetails.name);
            },
            child: Container(
              height: 240,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light ? AppColors.pastelBlue : AppColors.dark2400, //AppColors.white,
              ),
              child: CachedNetworkImage(
                imageUrl: inspirationItem.image,
                fit: BoxFit.fitWidth,
                alignment: Alignment.center,
                placeholder: (context, url) => Container(
                  color: AppColors.gray,
                  child: ProgressLoaderWidget(),
                ),
                errorWidget: (context, url, error) => Icon(Icons.error),
                placeholderFadeInDuration: Duration(milliseconds: 100),
                fadeInDuration: Duration(milliseconds: 200),
                fadeInCurve: Curves.easeInBack,
              ),
            ),
          ),
        ),
        Positioned(
          right: 12,
          top: 12,
          child: BlocSelector<InspirationCubit, InspirationState, bool>(
            selector: (state) => state.savingImageStatus == GeneralStatus.loading,
            builder: (context, isLoading) => GestureDetector(
              onTap: isLoading
                  ? null
                  : () {
                      context.read<InspirationCubit>().saveInspiration(inspirationItem.image);
                    },
              child: inspirationItem.id != null ? SvgPicture.asset(AppIcons.heartFilled) : SvgPicture.asset(AppIcons.heartEmpty),
            ),
          ),
        )
      ],
    );
  }
}
