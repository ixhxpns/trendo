import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:trendo/src/bloc/preferences/preferences_cubit.dart';
import 'package:trendo/src/bloc/preferences/preferences_state.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/constants/general_constants.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/mixins/select_form_options_mixin.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/ui/widgets/form_fields/grid_selector/grid_selector_widget.dart';
import 'package:trendo/src/ui/widgets/form_fields/decorated_selector_option/decorated_selector_option.dart';

final class ClothingStyleProfilePreferencesWidget extends StatelessWidget with SelectFormOptionsMixin {
  const ClothingStyleProfilePreferencesWidget({super.key, this.initialClothingStyles = const [], this.bottomSheetMode = false});

  final List<int> initialClothingStyles;
  final bool bottomSheetMode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.whatYourPreferredClothingStyle,
          style:
              bottomSheetMode ? Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle : Theme.of(context).extension<CustomTextThemeExtension>()?.profilePreferencesTitleStyle,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.chooseUpOptions(GeneralConstants.maxClothingStyleOptionsCount),
          style: const TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 16,
            color: AppColors.gray,
          ),
        ),
        const SizedBox(height: 24),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BlocSelector<PreferencesCubit, PreferencesState, List<ProfilePreferencesEntity>>(
              selector: (state) => state.clothingStyles,
              builder: (context, clothingStyleOptions) => GridSelectorWidget<List<int>>(
                formKey: ProfilePreferencesFormKeys.clothingStyle,
                initialValue: initialClothingStyles,
                fieldBuilder: (field) => clothingStyleOptions
                    .map(
                      (option) => GestureDetector(
                        onTap: () {
                          selectOptions<int>(option: option.id!, field: field, maxOptionsCount: GeneralConstants.maxClothingStyleOptionsCount);
                        },
                        child: DecoratedSelectorOption(
                          title: option.name,
                          icon: option.image,
                          isSelected: field.value?.contains(option.id) ?? false,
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
