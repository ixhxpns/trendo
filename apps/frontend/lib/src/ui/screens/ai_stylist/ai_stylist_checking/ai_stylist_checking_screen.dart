import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_cubit.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_state.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/ui/widgets/progress_indicators/app_linear_progress_indicator.dart';

final class AiStylistCheckingScreen extends StatelessWidget {
  const AiStylistCheckingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final weather = context.read<ProfileCubit>().state.weather;
    if (weather != null && weather.forecast.firstOrNull != null) {
      final forecast = weather.forecast.firstOrNull!;
      final int todayTemperature = ((forecast.minTemperature + forecast.maxTemperature) / 2).round();
      final dto = context.read<AiStylistCubit>().outfitAiCheckDto!.copyWith(
            temperature: todayTemperature,
            feelsLike: forecast.feelsLike,
            humidity: forecast.humidity,
            windkph: forecast.windkph,
            conditions: forecast.conditions,
          );
      context.read<AiStylistCubit>().outfitAiCheckDto = dto;
    }
    if (context.read<AuthCubit>().state.appAuthStatus == AuthStatus.unauthenticated) {
      context.read<AiStylistCubit>().getNonAuthAiStylistCheck();
    } else {
      context.read<AiStylistCubit>().getAiStylistCheck();
    }
    return BlocListener<AiStylistCubit, AiStylistState>(
      listenWhen: (prev, curr) => prev.gettingOutfitAiCheckStatus != curr.gettingOutfitAiCheckStatus,
      listener: (context, state) {
        if (state.gettingOutfitAiCheckStatus == GeneralStatus.success) {
          context.goNamed(AppRouterLinks.aiStylistOutfitCheck.name);
        } else if (state.gettingOutfitAiCheckStatus == GeneralStatus.error) {
          OverlayService.showToastNotification(message: context.l10n.somethingWentWrong, type: ToastificationType.error);
          context.goNamed(AppRouterLinks.aiStylist.name);
        }
      },
      child: Scaffold(
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(),
              SvgPicture.asset(
                AppIcons.sparkleFilled,
                colorFilter: const ColorFilter.mode(AppColors.blue, BlendMode.srcIn),
                height: 60,
                width: 60,
                fit: BoxFit.fill,
              ),
              _DescriptionContentWidget(),
              const AppLinearProgressIndicator(),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

final class _DescriptionContentWidget extends StatelessWidget {
  const _DescriptionContentWidget();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(
            context.l10n.checkingYourOutfit,
            style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistHeader,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.thisMayTakeUpTo30Seconds,
            style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistDescription,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
