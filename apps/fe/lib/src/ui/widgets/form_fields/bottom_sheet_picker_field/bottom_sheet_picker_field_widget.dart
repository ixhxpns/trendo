import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/form_theme.dart';

final class BottomSheetPickerFieldWidget<T> extends StatelessWidget {
  const BottomSheetPickerFieldWidget({
    super.key,
    required this.formKey,
    required this.onPickerOpen,
    required this.onSelect,
    this.validator,
    this.initialValue,
    this.canDismiss = true,
  });

  final String formKey;
  final T? initialValue;
  final List<Widget> Function() onPickerOpen;
  final String Function(T? value) onSelect;
  final bool canDismiss;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) {
    return FormBuilderField<T>(
      name: formKey,
      initialValue: initialValue,
      builder: (field) {
        final String selectedValue = onSelect(field.value);
        return GestureDetector(
          onTap: () async {
            final result = await OverlayService.showBottomSheet<T>(
              context: context,
              children: onPickerOpen(),
            );
            if (result != null) {
              field.didChange(result);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light ? CustomFormTheme.lightInputTheme.fillColor : CustomFormTheme.darkInputTheme.fillColor,
              borderRadius: CustomFormTheme.lightOutlinedInputBorder.borderRadius,
              border: Border.fromBorderSide(field.hasError
                  ? CustomFormTheme.lightOutlinedInputBorder.borderSide.copyWith(color: AppColors.red)
                  : Theme.of(context).brightness == Brightness.light
                      ? CustomFormTheme.lightOutlinedInputBorder.borderSide
                      : CustomFormTheme.darkOutlinedInputBorder.borderSide),
            ),
            padding: CustomFormTheme.lightInputTheme.contentPadding,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    selectedValue,
                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputTextStyle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.keyboard_arrow_down, color: Theme.of(context).brightness == Brightness.light ? AppColors.gray : AppColors.white),
              ],
            ),
          ),
        );
      },
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }
}
