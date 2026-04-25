import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/enums/cultural_preferences.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/ui/widgets/form_fields/decorated_selector_option/decorated_selector_option.dart';

final class CulturalClothingProfilePreferencesWidget extends StatelessWidget {
  const CulturalClothingProfilePreferencesWidget({super.key, this.initialValue, this.bottomSheetMode = false});

  final String? initialValue;
  final bool bottomSheetMode;
  final List<CulturalClothingPreferences> _options = CulturalClothingPreferences.values;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.anyCulturalClothingPreferences,
          style: bottomSheetMode
              ? Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle
              : Theme.of(context).extension<CustomTextThemeExtension>()?.profilePreferencesTitleStyle,
        ),
        const SizedBox(height: 24),
        FormBuilderField<String>(
          name: ProfilePreferencesFormKeys.culturalClothing,
          initialValue: initialValue,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: _options
                .map(
                  (option) => GestureDetector(
                    onTap: () {
                      field.didChange(option.title);
                    },
                    child: DecoratedSelectorOption(
                      title: option.title,
                      isSelected: field.value == option.title,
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
