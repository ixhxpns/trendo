import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/image_picker/image_picker_bottom_sheet_widget.dart';

mixin WardrobeMixin {
  Future<void> checkProfileFullHeightPhoto(BuildContext context, Future<void> Function(String photoUrl) createOutfit) async {
    final String? fullHeightPhoto = context.read<ProfileCubit>().state.currentProfile?.fullHeightPhoto;
    if (fullHeightPhoto == null || fullHeightPhoto.isEmpty) {
      await OverlayService.showBottomSheet(context: context, children: [
        ImagePickerBottomSheetWidget(
          title: context.l10n.personalizedStylePreview,
          description: context.l10n.uploadFullLengthPhotoDescription,
          onTakePhoto: () async {
            await context.read<ProfileCubit>().setNewProfileFullHeightImage(fromCamera: true);
            if (!context.mounted) {
              return;
            }
            await checkProfileFullHeightPhoto(context, createOutfit);
          },
          onPickFromGallery: () async {
            await context.read<ProfileCubit>().setNewProfileFullHeightImage(fromCamera: false);
            if (!context.mounted) {
              return;
            }
            await checkProfileFullHeightPhoto(context, createOutfit);
          },
        ),
      ]);
      return;
    }
    await createOutfit(fullHeightPhoto);
  }
}
