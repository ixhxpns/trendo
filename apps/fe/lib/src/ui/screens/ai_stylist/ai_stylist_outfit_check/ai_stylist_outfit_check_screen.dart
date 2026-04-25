import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_cubit.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_state.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/ui/widgets/ai_stylist/outfit_check/ai_stylist_outfit_check_feedback_widget.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/ai_stylist/delete_outfit_check_bottom_sheet.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/ai_stylist/save_outfit_check_bottom_sheet.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/auth/authenticator_required_bottom_sheet.dart';

final class AiStylistOutfitCheckScreen extends StatelessWidget {
  const AiStylistOutfitCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.outfitCheck),
        automaticallyImplyLeading: true,
        actions: [
          GestureDetector(
            onTap: () {
              if (context.read<AuthCubit>().state.appAuthStatus == AuthStatus.unauthenticated) {
                OverlayService.showBottomSheet(context: context, children: [AuthenticatorRequiredBottomSheetWidget()]);
              } else {
                if (context.read<AiStylistCubit>().state.outfitAiCheck?.id == null) {
                  OverlayService.showBottomSheet(context: context, children: [SaveOutfitCheckBottomSheet()]);
                } else {
                  OverlayService.showBottomSheet(context: context, children: [DeleteOutfitCheckBottomSheet()]);
                }
              }
            },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Builder(
                builder: (context) {
                  final iconColor = Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNull;
                  final ColorFilter? filter = iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null;
                  return SvgPicture.asset(
                    AppIcons.dotsThreeVertical,
                    colorFilter: filter,
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<AiStylistCubit, AiStylistState>(
        buildWhen: (previous, current) => previous.gettingOutfitAiCheckStatus != current.gettingOutfitAiCheckStatus || previous.outfitAiCheck != current.outfitAiCheck,
        builder: (context, state) => ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              child: Image(
                image: NetworkImage(state.outfitAiCheck!.image),
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            AiStylistOutfitCheckFeedbackWidget(outfitCheck: state.outfitAiCheck!),
          ],
        ),
      ),
    );
  }
}
