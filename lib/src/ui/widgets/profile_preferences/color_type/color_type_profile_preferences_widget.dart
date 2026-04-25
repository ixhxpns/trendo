import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:trendo/src/bloc/preferences/preferences_cubit.dart';
import 'package:trendo/src/bloc/preferences/preferences_state.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/ui/widgets/form_fields/grid_selector/grid_selector_widget.dart';
import 'package:trendo/src/ui/widgets/form_fields/decorated_selector_option/decorated_selector_option.dart';

final class ColorTypeProfilePreferencesWidget extends StatelessWidget {
  const ColorTypeProfilePreferencesWidget({
    super.key,
    this.initialEyesColor,
    this.initialSkinColor,
    this.initialHairColor,
    this.bottomSheetMode = false,
    this.childName,
  });

  final String? initialEyesColor;
  final String? initialSkinColor;
  final String? initialHairColor;
  final bool bottomSheetMode;
  final String? childName;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          childName != null ? context.l10n.whatChildColorType(childName!) : context.l10n.whatYourColorType,
          style:
              bottomSheetMode ? Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle : Theme.of(context).extension<CustomTextThemeExtension>()?.profilePreferencesTitleStyle,
        ),
        const SizedBox(height: 24),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 32,
          children: [
            BlocSelector<PreferencesCubit, PreferencesState, List<ProfilePreferencesEntity>>(
              selector: (state) => state.eyeColors,
              builder: (context, eyesColorOptions) => GridSelectorWidget<String>(
                formKey: ProfilePreferencesFormKeys.eyesColor,
                initialValue: initialEyesColor,
                fieldBuilder: (field) => eyesColorOptions
                    .map(
                      (option) => GestureDetector(
                        onTap: () {
                          field.didChange(option.name);
                        },
                        child: DecoratedSelectorOption(
                          title: option.name,
                          icon: option.image,
                          canChangeIconColor: false,
                          isSelected: field.value == option.name,
                        ),
                      ),
                    )
                    .toList(),
                label: Text(
                  context.l10n.eyes,
                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.gridSelectorLabelStyle,
                ),
                validator: FormBuilderValidators.required(errorText: context.l10n.pleaseChooseSomething),
              ),
            ),
            BlocSelector<PreferencesCubit, PreferencesState, List<ProfilePreferencesEntity>>(
              selector: (state) => state.skinColors,
              builder: (context, skinColors) => GridSelectorWidget<String>(
                formKey: ProfilePreferencesFormKeys.skinColor,
                initialValue: initialSkinColor,
                label: Text(
                  context.l10n.skin,
                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.gridSelectorLabelStyle,
                ),
                fieldBuilder: (field) => skinColors
                    .map(
                      (option) => GestureDetector(
                        onTap: () {
                          field.didChange(option.name);
                        },
                        child: DecoratedSelectorOption(
                          title: option.name,
                          color: option.color,
                          isSelected: field.value == option.name,
                        ),
                      ),
                    )
                    .toList(),
                validator: FormBuilderValidators.required(errorText: context.l10n.pleaseChooseSomething),
              ),
            ),
            BlocSelector<PreferencesCubit, PreferencesState, List<ProfilePreferencesEntity>>(
              selector: (state) => state.hairColors,
              builder: (context, hairColors) => GridSelectorWidget<String>(
                formKey: ProfilePreferencesFormKeys.hairColor,
                initialValue: initialHairColor,
                label: Text(
                  context.l10n.hairColor,
                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.gridSelectorLabelStyle,
                ),
                fieldBuilder: (field) => hairColors
                    .map(
                      (option) => GestureDetector(
                        onTap: () {
                          field.didChange(option.name);
                        },
                        child: DecoratedSelectorOption(
                          title: option.name,
                          color: option.color,
                          isSelected: field.value == option.name,
                        ),
                      ),
                    )
                    .toList(),
                validator: FormBuilderValidators.required(errorText: context.l10n.pleaseChooseSomething),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
