import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_state.dart';
import 'package:trendo/src/domain/models/dtos/calendar_outfit_dto.dart';
import 'package:trendo/src/domain/models/entities/filter_button_entity.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/occasions/bottom_sheet_occasions_widget.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/wardrobe/outfits/wardrobe_outfits_widget.dart';

final class ProfileOutfitsScreen extends StatelessWidget {
  const ProfileOutfitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<ProfileCubit>().initProfileOutfitScreenState();
    context.read<WardrobeCubit>().initProfileOutfitScreenState();
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.savingCalendarOutfitStatus != current.savingCalendarOutfitStatus,
      listener: (context, state) {
        if (state.savingCalendarOutfitStatus == GeneralStatus.success) {
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.outfits),
        ),
        backgroundColor: AppColors.flashWhite,
        body: BlocBuilder<WardrobeCubit, WardrobeState>(
          buildWhen: (previous, current) => previous.profileOccasions != current.profileOccasions || previous.profileOutfits != current.profileOutfits,
          builder: (context, state) {
            if (state.profileOutfits != null) {
              final filterButtons = state.profileOccasions.map((occasion) => FilterButtonEntity(id: occasion.id, label: occasion.name)).toList();
              filterButtons.insert(0, FilterButtonEntity(id: 0, label: context.l10n.allOutfits));
              return BlocSelector<ProfileCubit, ProfileState, CalendarOutfitDto?>(
                selector: (profileState) => profileState.calendarOutfitDto,
                builder: (context, calendarOutfitDto) => WardrobeOutfitsWidget(
                  showRadioButton: true,
                  occasionFilterButtons: filterButtons,
                  outfits: state.profileOutfits!.items,
                  selectedOutfitId: calendarOutfitDto?.outfitId,
                  onFilterOutfits: (filterId) => context.read<WardrobeCubit>().getOutfits(filterId: filterId),
                  onSelectOutfit: (id) => context.read<ProfileCubit>().setCalendarOutfitDto(outfitId: id),
                ),
              );
            }
            return const ProgressLoaderWidget();
          },
        ),
        bottomNavigationBar: BlocBuilder<ProfileCubit, ProfileState>(
          buildWhen: (previous, current) => previous != current,
          builder: (context, state) {
            final bool isLoading = state.savingCalendarOutfitStatus == GeneralStatus.loading;
            return state.calendarOutfitDto?.outfitId != null
                ? ColoredBox(
                    color: Theme.of(context).brightness == Brightness.light ? AppColors.white : AppColors.dark2500,
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: FilledButton(
                          onPressed: isLoading
                              ? null
                              : () {
                                  final occasions = context.read<WardrobeCubit>().state.allOccasions;
                                  final selectedOccasion = occasions.firstWhere(
                                    (element) => element.id == state.calendarOutfitDto!.occasionId,
                                    orElse: () => occasions.first,
                                  );
                                  OverlayService.showBottomSheet(context: context, children: [
                                    Expanded(
                                      child: BottomSheetOccasionsWidget(
                                        occasions: occasions,
                                        initialValue: selectedOccasion.id,
                                      ),
                                    ),
                                  ]).then((occasionId) {
                                    if (occasionId != null && context.mounted) {
                                      context.read<ProfileCubit>().setCalendarOutfitDto(occasionId: occasionId);
                                      context.read<ProfileCubit>().addOutfitToCalendar();
                                    }
                                  });
                                },
                          child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.chooseThisOutfit),
                        ),
                      ),
                    ),
                  )
                : const SizedBox();
          },
        ),
      ),
    );
  }
}
