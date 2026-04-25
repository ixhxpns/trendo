import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/enums/body_type_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/ui/widgets/form_fields/decorated_selector_option/decorated_selector_option.dart';

final class BodyTypeProfilePreferencesWidget extends StatelessWidget {
  const BodyTypeProfilePreferencesWidget({super.key, this.initialValue, this.bottomSheetMode = false});

  final String? initialValue;
  final bool bottomSheetMode;
  final List<BodyType> _options = BodyType.values;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.whatYourBodyType,
          style: bottomSheetMode
              ? Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle
              : Theme.of(context).extension<CustomTextThemeExtension>()?.profilePreferencesTitleStyle,
        ),
        const SizedBox(height: 24),
        FormBuilderField<String>(
          name: ProfilePreferencesFormKeys.bodyType,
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
                      description: option.description,
                      icon: option.icon,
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
