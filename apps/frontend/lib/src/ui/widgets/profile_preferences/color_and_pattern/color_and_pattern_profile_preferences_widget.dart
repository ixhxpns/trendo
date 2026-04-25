import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:trendo/src/bloc/preferences/preferences_cubit.dart';
import 'package:trendo/src/bloc/preferences/preferences_state.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/mixins/select_form_options_mixin.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/ui/widgets/form_fields/decorated_selector_option/decorated_selector_option.dart';
import 'package:trendo/src/ui/widgets/form_fields/grid_selector/grid_selector_widget.dart';

final class ColorAndPatternProfilePreferencesWidget extends StatelessWidget with SelectFormOptionsMixin {
  const ColorAndPatternProfilePreferencesWidget({
    super.key,
    this.initialColors = const [],
    this.initialPatterns = const [],
    this.bottomSheetMode = false,
    this.childName,
    this.isAvoidMode = false,
  });

  final List<int> initialColors;
  final List<int> initialPatterns;
  final bool bottomSheetMode;
  final String? childName;
  final bool isAvoidMode;

  @override
  Widget build(BuildContext context) {
    final String title;
    if (isAvoidMode) {
      title = context.l10n.whatColorsWouldYouLikeAvoid;
    } else {
      title = childName != null ? context.l10n.whatChildFavouriteColorsPatterns(childName!) : context.l10n.whatYourFavouriteColorsPatterns;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: bottomSheetMode
              ? Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle
              : Theme.of(context).extension<CustomTextThemeExtension>()?.profilePreferencesTitleStyle,
        ),
        const SizedBox(height: 8),
        Text(
          isAvoidMode ? context.l10n.dontChooseAnyIfYouAreOpenToAllColors : context.l10n.weAlreadyChoseRecommendedOptions,
          style: const TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 16,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: 24),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 32,
          children: [
            BlocSelector<PreferencesCubit, PreferencesState, List<ProfilePreferencesEntity>>(
              selector: (state) => state.colors,
              builder: (context, colors) => GridSelectorWidget<List<int>>(
                formKey: isAvoidMode ? ProfilePreferencesFormKeys.avoidColors : ProfilePreferencesFormKeys.favouriteColors,
                fieldBuilder: (field) => colors
                    .map(
                      (option) => GestureDetector(
                        onTap: () {
                          selectOptions<int>(option: option.id!, field: field);
                        },
                        child: DecoratedSelectorOption(
                          title: option.name,
                          color: option.color,
                          isSelected: field.value?.contains(option.id) ?? false,
                        ),
                      ),
                    )
                    .toList(),
                initialValue: initialColors,
                label: Text(context.l10n.colors, style: Theme.of(context).extension<CustomTextThemeExtension>()?.gridSelectorLabelStyle),
                validator: FormBuilderValidators.required(errorText: context.l10n.pleaseChooseSomething),
              ),
            ),
            BlocSelector<PreferencesCubit, PreferencesState, List<ProfilePreferencesEntity>>(
              selector: (state) => state.patterns,
              builder: (context, patterns) => GridSelectorWidget<List<int>>(
                formKey: isAvoidMode ? ProfilePreferencesFormKeys.avoidPatterns : ProfilePreferencesFormKeys.colorPatterns,
                fieldBuilder: (field) => patterns
                    .map(
                      (option) => GestureDetector(
                        onTap: () {
                          selectOptions<int>(option: option.id!, field: field);
                        },
                        child: DecoratedSelectorOption(
                          title: option.name,
                          image: option.image,
                          isSelected: field.value?.contains(option.id) ?? false,
                        ),
                      ),
                    )
                    .toList(),
                initialValue: initialPatterns,
                label: Text(context.l10n.patterns, style: Theme.of(context).extension<CustomTextThemeExtension>()?.gridSelectorLabelStyle),
                validator: FormBuilderValidators.required(errorText: context.l10n.pleaseChooseSomething),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
