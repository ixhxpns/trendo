import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_cubit.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_state.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/domain/models/dtos/ai_stylist_dto.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/ui/widgets/ai_stylist/empty/ai_stylist_empty_widget.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/ai_stylist/ai_stylist_additional_params_bottom_sheet_widget.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/ai_stylist/info_outfit_check_bottom_sheet.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/auth/authenticator_required_bottom_sheet.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/image_picker/image_picker_bottom_sheet_widget.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';

final class AiStylistOverviewScreen extends StatefulWidget {
  const AiStylistOverviewScreen({super.key});

  @override
  State<AiStylistOverviewScreen> createState() => _AiStylistOverviewScreenState();
}

final class _AiStylistOverviewScreenState extends State<AiStylistOverviewScreen> {
  void _showImageSource(BuildContext context) {
    if (context.read<AuthCubit>().state.appAuthStatus == AuthStatus.unauthenticated && context.read<AiStylistCubit>().state.allOutfitAiChecks.isNotEmpty == true) {
      OverlayService.showBottomSheet(context: context, children: [AuthenticatorRequiredBottomSheetWidget()]);
    } else {
      context.read<AiStylistCubit>().outfitAiCheck = null;
      OverlayService.showBottomSheet(context: context, children: [
        ImagePickerBottomSheetWidget(
          title: context.l10n.outfitCheck,
          onTakePhoto: () => context.read<AiStylistCubit>().getNewImage(fromCamera: true),
          onPickFromGallery: () => context.read<AiStylistCubit>().getNewImage(fromCamera: false),
        )
      ]);
    }
  }

  @override
  initState() {
    super.initState();
    context.read<WardrobeCubit>().getAllOccasions();
    context.read<ProfileCubit>().getWeather();
    if (context.read<AuthCubit>().state.appAuthStatus == AuthStatus.unauthenticated) {
      context.read<AiStylistCubit>().loadSavedOutfitChecks();
    } else if (context.read<AuthCubit>().state.appAuthStatus == AuthStatus.authenticated) {
      context.read<AiStylistCubit>().getAllOutfitChecks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AiStylistCubit, AiStylistState>(
      listenWhen: (previous, current) =>
          previous.preparingOutfitAiCheckDtoStatus != current.preparingOutfitAiCheckDtoStatus && current.preparingOutfitAiCheckDtoStatus == GeneralStatus.success,
      listener: (context, state) {
        final occasions = context.read<WardrobeCubit>().state.allOccasions;
        OverlayService.showBottomSheet<Map<String, dynamic>>(context: context, children: [
          Expanded(child: AiStylistAdditionalParamsBottomSheetWidget(occasions: occasions)),
        ]).then((aiFormData) {
          if (aiFormData != null && context.mounted) {
            final dto = state.outfitAiCheckDto != null
                ? state.outfitAiCheckDto!.copyWith(
                    occasionId: aiFormData[AiStylistFormKeys.occasion],
                    specificEvent: aiFormData[AiStylistFormKeys.specificEvent],
                    dressCode: aiFormData[AiStylistFormKeys.dressCode],
                    duration: aiFormData[AiStylistFormKeys.eventDuration],
                    activities: aiFormData[AiStylistFormKeys.activities],
                  )
                : AiStylistDto(
                    occasionId: aiFormData[AiStylistFormKeys.occasion],
                    specificEvent: aiFormData[AiStylistFormKeys.specificEvent],
                    dressCode: aiFormData[AiStylistFormKeys.dressCode],
                    duration: aiFormData[AiStylistFormKeys.eventDuration],
                    activities: aiFormData[AiStylistFormKeys.activities],
                  );
            context.read<AiStylistCubit>().outfitAiCheckDto = dto;
            context.goNamed(AppRouterLinks.aiStylistChecking.name);
          }
        });
      },
      buildWhen: (previous, current) =>
          previous.gettingAllOutfitChecksStatus != current.gettingAllOutfitChecksStatus || previous.allOutfitAiChecks != current.allOutfitAiChecks,
      builder: (context, state) {
        if (state.gettingAllOutfitChecksStatus != GeneralStatus.success) {
          return Scaffold(body: ProgressLoaderWidget());
        } else if (state.allOutfitAiChecks.isNotEmpty == true) {
          return Scaffold(
            appBar: AppBar(
              title: Text(context.l10n.outfitCheck),
              automaticallyImplyLeading: false,
              actions: [
                GestureDetector(
                  onTap: () {
                    OverlayService.showBottomSheet(context: context, children: [InfoOutfitCheckBottomSheet()]);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Builder(
                      builder: (context) {
                        final iconColor = Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNull;
                        final ColorFilter? filter = iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null;
                        return SvgPicture.asset(
                          AppIcons.info,
                          colorFilter: filter,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            body: Stack(
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  childAspectRatio: 0.8,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: state.allOutfitAiChecks
                      .map((e) => _SavedOutfitCheckItem(
                            image: e.image,
                            onTap: () {
                              context.read<AiStylistCubit>().outfitAiCheck = e;
                              context.goNamed(AppRouterLinks.aiStylistOutfitCheck.name);
                            },
                          ))
                      .toList(),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 24,
                  child: FilledButton(
                    style: Theme.of(context).brightness == Brightness.light
                        ? OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.flashWhite, width: 1, style: BorderStyle.solid))
                        : OutlinedButton.styleFrom(backgroundColor: AppColors.darkBlue400),
                    onPressed: () => _showImageSource(context),
                    child: Text(context.l10n.checkNewOutfit),
                  ),
                ),
              ],
            ),
          );
        } else {
          return Scaffold(
            body: AiStylistEmptyWidget(onCallImageBottomSheet: () => _showImageSource(context)),
          );
        }
      },
    );
  }
}

final class _SavedOutfitCheckItem extends StatelessWidget {
  final String image;
  final Function() onTap;

  const _SavedOutfitCheckItem({
    required this.image,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: Image(
          image: NetworkImage(image),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
