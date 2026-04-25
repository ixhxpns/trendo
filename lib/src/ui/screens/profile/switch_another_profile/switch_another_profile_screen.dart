import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_cubit.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/bloc/shopping/shopping_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/themes/color_variables.dart';

final class SwitchToAnotherProfileScreen extends StatelessWidget {
  const SwitchToAnotherProfileScreen({super.key, this.childId});

  final int? childId;

  @override
  Widget build(BuildContext context) {
    if (childId != null) {
      context.read<ProfileCubit>().setChildAsCurrentProfile(childId!);
    } else {
      context.read<ProfileCubit>().setParentAsCurrentProfile();
    }
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.switchingCurrentProfileStatus != current.switchingCurrentProfileStatus,
      listener: (context, state) {
        if (state.switchingCurrentProfileStatus == GeneralStatus.success) {
          context.read<ProfileCubit>().resetState(clearStorage: false);
          context.read<WardrobeCubit>().resetState(clearStorage: false);
          context.read<InspirationCubit>().resetState();
          context.read<AiStylistCubit>().resetState();
          context.read<ShoppingCubit>().resetState();
          context.goNamed(AppRouterLinks.profile.name);
        } else if (state.switchingCurrentProfileStatus == GeneralStatus.error) {
          OverlayService.showToastNotification(message: context.l10n.somethingWentWrongTryLater, type: ToastificationType.error);
          context.goNamed(AppRouterLinks.profile.name);
        }
      },
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              const SizedBox(width: 50, height: 50, child: CircularProgressIndicator(color: AppColors.silver)),
              Text(context.l10n.switchingToAnotherProfile, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputTextStyle),
            ],
          ),
        ),
      ),
    );
  }
}
