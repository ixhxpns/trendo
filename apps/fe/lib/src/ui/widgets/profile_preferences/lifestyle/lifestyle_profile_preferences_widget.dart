import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/constants/general_constants.dart';
import 'package:trendo/src/enums/lifestyle_preferences_enum.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/mixins/select_form_options_mixin.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/ui/widgets/form_fields/decorated_selector_option/decorated_selector_option.dart';

final class LifestyleProfilePreferencesWidget extends StatelessWidget with SelectFormOptionsMixin {
  const LifestyleProfilePreferencesWidget({super.key, this.initialValue = const [], this.bottomSheetMode = false});

  final List<String>? initialValue;
  final bool bottomSheetMode;
  final List<LifestylePreferences> _options = LifestylePreferences.values;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.whatAreYourLifestyleNeeds,
          style: bottomSheetMode
              ? Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle
              : Theme.of(context).extension<CustomTextThemeExtension>()?.profilePreferencesTitleStyle,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.chooseUpOptions(GeneralConstants.maxLifestyleOptionsCount),
          style: const TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 16,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: 24),
        FormBuilderField<List<String>>(
          name: ProfilePreferencesFormKeys.lifestyle,
          initialValue: initialValue,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: _options
                .map(
                  (option) => GestureDetector(
                    onTap: () {
                      selectOptions<String>(option: option.name, field: field, maxOptionsCount: GeneralConstants.maxLifestyleOptionsCount);
                    },
                    child: DecoratedSelectorOption(
                      title: option.name,
                      icon: option.icon,
                      isSelected: field.value?.contains(option.name) ?? false,
                    ),
                  ),
                )
                .toList(),
          ),
          validator: FormBuilderValidators.required(errorText: context.l10n.pleaseChooseSomething),
        ),
      ],
    );
  }
}
