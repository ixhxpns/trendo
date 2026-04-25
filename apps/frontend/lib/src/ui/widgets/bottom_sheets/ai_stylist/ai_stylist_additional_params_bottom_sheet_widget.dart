import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_occasion_entity.dart';
import 'package:trendo/src/enums/activities_enum.dart';
import 'package:trendo/src/enums/concerns_enum.dart';
import 'package:trendo/src/enums/dress_code_enum.dart';
import 'package:trendo/src/enums/event_duration_enum.dart';
import 'package:trendo/src/enums/specific_event_enum.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/button_wrapper/bottom_sheet_button_wrapper_widget.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/occasions/bottom_sheet_occasions_widget.dart';
import 'package:trendo/src/ui/widgets/form_fields/bottom_sheet_picker_field/bottom_sheet_picker_field_widget.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

final class AiStylistAdditionalParamsBottomSheetWidget extends StatefulWidget {
  const AiStylistAdditionalParamsBottomSheetWidget({super.key, required this.occasions});

  final List<WardrobeOccasionEntity> occasions;

  @override
  State<AiStylistAdditionalParamsBottomSheetWidget> createState() => _AiStylistAdditionalParamsBottomSheetWidgetState();
}

final class _AiStylistAdditionalParamsBottomSheetWidgetState extends State<AiStylistAdditionalParamsBottomSheetWidget> {
  final _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return FormBuilder(
      key: _formKey,
      child: ListView(
        children: [
          Padding(
            padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(bottom: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.occasion, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
                const SizedBox(height: 6),
                BottomSheetPickerFieldWidget<int>(
                  formKey: AiStylistFormKeys.occasion,
                  initialValue: _formKey.currentState?.fields[AiStylistFormKeys.occasion]?.value,
                  validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
                  onPickerOpen: () => [
                    Expanded(
                      child: BottomSheetOccasionsWidget(
                        occasions: widget.occasions,
                        buttonLabel: context.l10n.next,
                        initialValue: _formKey.currentState?.fields[AiStylistFormKeys.occasion]?.value,
                      ),
                    ),
                  ],
                  onSelect: (value) {
                    if (value != null) {
                      final selectedOccasion = widget.occasions.firstWhere(
                        (element) => element.id == value,
                        orElse: () => WardrobeOccasionEntity(id: 0, name: '', description: '', image: ''),
                      );
                      return '${selectedOccasion.name} (${selectedOccasion.description})';
                    }
                    return '';
                  },
                ),
                const SizedBox(height: 16),
                Text(context.l10n.specificEvent, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
                const SizedBox(height: 6),
                BottomSheetPickerFieldWidget<String>(
                  formKey: AiStylistFormKeys.specificEvent,
                  initialValue: _formKey.currentState?.fields[AiStylistFormKeys.specificEvent]?.value,
                  onPickerOpen: () => [
                    Expanded(
                      child: _AiStylistParamsRadioPickerBottomSheetWidget(
                        options: SpecificEvent.values.map((item) => item.name).toList(),
                        initialValue: _formKey.currentState?.fields[AiStylistFormKeys.specificEvent]?.value,
                        title: context.l10n.specificEvent,
                      ),
                    ),
                  ],
                  onSelect: (value) => value ?? '(optional)',
                ),
                const SizedBox(height: 16),
                Text(context.l10n.dressCode, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
                const SizedBox(height: 6),
                BottomSheetPickerFieldWidget<String>(
                  formKey: AiStylistFormKeys.dressCode,
                  initialValue: _formKey.currentState?.fields[AiStylistFormKeys.dressCode]?.value,
                  onPickerOpen: () => [
                    Expanded(
                      child: _AiStylistParamsRadioPickerBottomSheetWidget(
                        options: DressCode.values.map((item) => item.name).toList(),
                        initialValue: _formKey.currentState?.fields[AiStylistFormKeys.dressCode]?.value,
                        title: context.l10n.dressCode,
                      ),
                    ),
                  ],
                  onSelect: (value) => value ?? '(optional)',
                ),
                const SizedBox(height: 16),
                Text(context.l10n.eventDuration, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
                const SizedBox(height: 6),
                BottomSheetPickerFieldWidget<String>(
                  formKey: AiStylistFormKeys.eventDuration,
                  initialValue: _formKey.currentState?.fields[AiStylistFormKeys.eventDuration]?.value,
                  onPickerOpen: () => [
                    Expanded(
                      child: _AiStylistParamsRadioPickerBottomSheetWidget(
                        options: EventDuration.values.map((item) => item.name).toList(),
                        initialValue: _formKey.currentState?.fields[AiStylistFormKeys.eventDuration]?.value,
                        title: context.l10n.eventDuration,
                      ),
                    ),
                  ],
                  onSelect: (value) => value ?? '(optional)',
                ),
                const SizedBox(height: 16),
                Text(context.l10n.activities, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
                const SizedBox(height: 6),
                BottomSheetPickerFieldWidget<String>(
                  formKey: AiStylistFormKeys.activities,
                  initialValue: _formKey.currentState?.fields[AiStylistFormKeys.activities]?.value,
                  onPickerOpen: () => [
                    Expanded(
                      child: _AiStylistParamsRadioPickerBottomSheetWidget(
                        options: Activities.values.map((item) => item.name).toList(),
                        initialValue: _formKey.currentState?.fields[AiStylistFormKeys.activities]?.value,
                        title: context.l10n.activities,
                      ),
                    ),
                  ],
                  onSelect: (value) => value ?? '(optional)',
                ),
                const SizedBox(height: 16),
                Text(context.l10n.anyConcerns, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
                const SizedBox(height: 6),
                BottomSheetPickerFieldWidget<String>(
                  formKey: AiStylistFormKeys.anyConcerns,
                  initialValue: _formKey.currentState?.fields[AiStylistFormKeys.anyConcerns]?.value,
                  onPickerOpen: () => [
                    Expanded(
                      child: _AiStylistParamsRadioPickerBottomSheetWidget(
                        options: Concerns.values.map((item) => item.name).toList(),
                        initialValue: _formKey.currentState?.fields[AiStylistFormKeys.anyConcerns]?.value,
                        title: context.l10n.anyConcerns,
                      ),
                    ),
                  ],
                  onSelect: (value) => value ?? '(optional)',
                ),
              ],
            ),
          ),
          BottomSheetButtonWrapperWidget(
            child: FilledButton(
              onPressed: () {
                if (_formKey.currentState?.saveAndValidate() == true) {
                  context.pop(_formKey.currentState!.value);
                }
              },
              child: Text(context.l10n.next),
            ),
          ),
        ],
      ),
    );
  }
}

final class _AiStylistParamsRadioPickerBottomSheetWidget extends StatefulWidget {
  const _AiStylistParamsRadioPickerBottomSheetWidget({required this.title, this.options = const [], this.initialValue});

  final List<String> options;
  final String? initialValue;
  final String title;

  @override
  State<_AiStylistParamsRadioPickerBottomSheetWidget> createState() => _AiStylistParamsRadioPickerBottomSheetWidgetState();
}

final class _AiStylistParamsRadioPickerBottomSheetWidgetState extends State<_AiStylistParamsRadioPickerBottomSheetWidget> {
  final _formFieldKey = GlobalKey<FormBuilderFieldState>();

  @override
  Widget build(BuildContext context) {
    final formOptions = widget.options
        .map(
          (option) => FormBuilderFieldOption<String>(
            value: option,
            child: Text(option, style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoDescription),
          ),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
          child: Text(widget.title, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
        ),
        Expanded(
          child: FormBuilderRadioGroup<String>(
            key: _formFieldKey,
            name: widget.title,
            options: formOptions,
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
            child: Text(context.l10n.choose),
          ),
        ),
      ],
    );
  }
}
