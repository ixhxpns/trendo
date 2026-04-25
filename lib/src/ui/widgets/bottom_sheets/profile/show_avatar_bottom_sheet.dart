import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/button_wrapper/bottom_sheet_button_wrapper_widget.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/image_picker/image_picker_bottom_sheet_widget.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';

final class ShowAvatarBottomSheet extends StatelessWidget {
  const ShowAvatarBottomSheet({
    super.key,
    required this.imageUrl,
  });

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.updatingProfileStatus != current.updatingProfileStatus && current.updatingProfileStatus == GeneralStatus.success,
      listener: (context, state) => context.pop(),
      child: Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
              child: Text(context.l10n.changeAvatar, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.scaleDown,
                    ),
                  ),
                ),
              ),
            ),
            BottomSheetButtonWrapperWidget(
              child: BlocSelector<ProfileCubit, ProfileState, bool>(
                selector: (state) => state.updatingProfileStatus == GeneralStatus.loading,
                builder: (context, isLoading) => FilledButton(
                  onPressed: isLoading
                      ? null
                      : () => OverlayService.showBottomSheet(context: context, children: [
                            ImagePickerBottomSheetWidget(
                              title: context.l10n.changeAvatar,
                              onTakePhoto: () => context.read<ProfileCubit>().setNewProfileImage(fromCamera: true),
                              onPickFromGallery: () => context.read<ProfileCubit>().setNewProfileImage(fromCamera: false),
                            )
                          ]),
                  child: isLoading ? ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.changeAvatar),
                ),
              ),
            ),
            Padding(
              padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(top: 4, bottom: 12),
              child: OutlinedButton(
                onPressed: () => context.pop(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                child: Text(context.l10n.cancel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
