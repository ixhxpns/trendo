import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/domain/services/camera_service.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/mixins/image_mixin.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/image_picker/image_picker_bottom_sheet_widget.dart';

final class UploadFullHeightPhotoWidget extends StatefulWidget {
  const UploadFullHeightPhotoWidget({super.key, this.initialPhoto, this.bottomSheetMode = false});

  final String? initialPhoto;
  final bool bottomSheetMode;

  @override
  State<UploadFullHeightPhotoWidget> createState() => _UploadFullHeightPhotoWidgetState();
}

final class _UploadFullHeightPhotoWidgetState extends State<UploadFullHeightPhotoWidget> with ImageMixin {
  final CameraService _cameraService = CameraService();

  Future<void> _takePhoto({required FormFieldState<String?> field}) async {
    final photo = await _cameraService.takePicture();
    if (photo != null) {
      field.didChange(photo.path);
    }
  }

  Future<void> _getLibraryPhoto({required FormFieldState<String?> field}) async {
    final photo = await _cameraService.getPictureFromGallery();
    if (photo != null) {
      field.didChange(photo.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.uploadYourFullLengthPhoto,
          style: widget.bottomSheetMode
              ? Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle
              : Theme.of(context).extension<CustomTextThemeExtension>()?.profilePreferencesTitleStyle,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.soAIGeneratesOutfitsWithYourFeatures,
          style: const TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 16,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: 24),
        FormBuilderField<String?>(
          name: ProfilePreferencesFormKeys.fullHeightPhoto,
          initialValue: widget.initialPhoto,
          builder: (field) => GestureDetector(
            onTap: () => OverlayService.showBottomSheet(
              context: context,
              children: [
                ImagePickerBottomSheetWidget(
                  onTakePhoto: () => _takePhoto(field: field),
                  onPickFromGallery: () => _getLibraryPhoto(field: field),
                ),
              ],
            ),
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: DottedBorder(
                dashPattern: [9, 4],
                strokeWidth: 1,
                color: AppColors.gray,
                borderType: BorderType.RRect,
                borderPadding: const EdgeInsets.all(2),
                radius: Radius.circular(12),
                child: Center(
                  child: field.value != null
                      ? ClipRRect(
                          clipBehavior: Clip.hardEdge,
                          borderRadius: BorderRadius.circular(12),
                          child: Image(
                            image: getImageProvider(field.value, isFile: true),
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 8,
                          children: [
                            const Icon(Icons.add_rounded, color: AppColors.jet, size: 32),
                            Text(
                              context.l10n.addPhoto,
                              style: Theme.of(context).extension<CustomTextThemeExtension>()?.insightsSubHeader,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
