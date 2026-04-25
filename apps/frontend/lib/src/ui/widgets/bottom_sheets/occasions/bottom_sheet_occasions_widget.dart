import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_occasion_entity.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/button_wrapper/bottom_sheet_button_wrapper_widget.dart';

final class BottomSheetOccasionsWidget extends StatefulWidget {
  const BottomSheetOccasionsWidget({super.key, this.occasions = const [], this.initialValue, this.buttonLabel});

  final String? buttonLabel;
  final List<WardrobeOccasionEntity> occasions;
  final int? initialValue;

  @override
  State<BottomSheetOccasionsWidget> createState() => BottomSheetOccasionsWidgetState();
}

final class BottomSheetOccasionsWidgetState extends State<BottomSheetOccasionsWidget> {
  final _formFieldKey = GlobalKey<FormBuilderFieldState>();

  @override
  void initState() {
    super.initState();
    if (widget.initialValue != null) {
      Future.delayed(Duration(milliseconds: 500)).then((_) {
        setState(() {
          _formFieldKey.currentState?.validate();
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
          child: Text(context.l10n.occasion, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
        ),
        Expanded(
          child: FormBuilderRadioGroup<int>(
            key: _formFieldKey,
            name: 'occasions',
            options: widget.occasions
                .map(
                  (option) => FormBuilderFieldOption<int>(
                    value: option.id,
                    child: RichText(
                      text: TextSpan(
                        text: option.name,
                        style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoDescription,
                        children: [
                          TextSpan(text: ' (${option.description})', style: const TextStyle(color: AppColors.gray)),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
            initialValue: widget.initialValue,
            validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
            decoration: const InputDecoration(
              border: OutlineInputBorder(borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide.none),
              contentPadding: EdgeInsets.only(top: 16, right: 16, bottom: 4, left: 2),
              isCollapsed: true,
              isDense: true,
            ),
            orientation: OptionsOrientation.vertical,
            onChanged: (value) {
              setState(() {
                _formFieldKey.currentState?.save();
                _formFieldKey.currentState?.validate();
              });
            },
          ),
        ),
        BottomSheetButtonWrapperWidget(
          child: FilledButton(
            onPressed: _formFieldKey.currentState?.isValid ?? false ? () => context.pop(_formFieldKey.currentState!.value) : null,
            child: Text(widget.buttonLabel ?? context.l10n.choose),
          ),
        ),
      ],
    );
  }
}
