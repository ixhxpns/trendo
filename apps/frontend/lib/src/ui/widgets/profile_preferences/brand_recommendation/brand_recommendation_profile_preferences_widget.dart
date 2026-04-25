import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:trendo/src/bloc/preferences/preferences_cubit.dart';
import 'package:trendo/src/bloc/preferences/preferences_state.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_brand_category_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';

final class BrandRecommendationProfilePreferencesWidget extends StatelessWidget {
  const BrandRecommendationProfilePreferencesWidget({super.key, this.initialBrands = const [], this.bottomSheetMode = false});

  final List<int> initialBrands;
  final bool bottomSheetMode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.whichBrandsWouldYouLikeSeeRecommendationsFrom,
          style:
              bottomSheetMode ? Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle : Theme.of(context).extension<CustomTextThemeExtension>()?.profilePreferencesTitleStyle,
        ),
        const SizedBox(height: 24),
        BlocSelector<PreferencesCubit, PreferencesState, List<BrandCategoryProfilePreferencesEntity>>(
          selector: (state) => state.brandCategories,
          builder: (context, brandCategories) => FormBuilderField<List<int>>(
            name: ProfilePreferencesFormKeys.brands,
            initialValue: initialBrands,
            validator: FormBuilderValidators.required(errorText: context.l10n.pleaseChooseSomething),
            builder: (field) {
              final List<String> categories = [];
              final List<Widget> brandWidgets = brandCategories.map((option) {
                categories.add(option.name);
                return _BrandCard(
                  categoryName: option.name,
                  brands: option.brands,
                  initialBrands: initialBrands,
                  onBrandChange: (value) {
                    if (value != null && value.isNotEmpty) {
                      final List<int> selectedBrands = field.value != null ? [...field.value!] : [];
                      final List<int> optionIds = option.brands.map((brand) => brand.id!).toList();
                      selectedBrands.removeWhere((brandId) => brandId == 0 || optionIds.contains(brandId));
                      if (value.contains(0)) {
                        FormBuilder.of(context)!.fields[option.name]?.didChange(optionIds);
                      } else {
                        selectedBrands.addAll(value);
                        field.didChange(selectedBrands);
                      }
                    }
                  },
                );
              }).toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: brandWidgets,
              );
            },
          ),
        ),
      ],
    );
  }
}

final class _BrandCard extends StatelessWidget {
  const _BrandCard({
    required this.categoryName,
    required this.brands,
    required this.onBrandChange,
    this.initialBrands = const [],
  });

  final String categoryName;
  final List<ProfilePreferencesEntity> brands;
  final List<int> initialBrands;
  final void Function(List<int>? value) onBrandChange;

  @override
  Widget build(BuildContext context) {
    return Card.filled(
      color: Theme.of(context).brightness == Brightness.light ? AppColors.seaSalt : AppColors.darkBlue400,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            Text('$categoryName brands', style: Theme.of(context).extension<CustomTextThemeExtension>()?.cardTitle),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: FormBuilderCheckboxGroup<int>(
                name: categoryName,
                initialValue: initialBrands,
                checkColor: Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNight,
                activeColor: Theme.of(context).extension<IconColorsThemeExtension>()?.dark2500LightWhite,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.light ? AppColors.whiteSmoke : AppColors.lightBlue300,
                  contentPadding: EdgeInsets.all(4),
                ),
                onChanged: onBrandChange,
                options: [
                  FormBuilderFieldOption(
                    value: 0,
                    child: Row(
                      children: [
                        Text(
                          'All ${categoryName.toLowerCase()} brands',
                          style: Theme.of(context).extension<CustomTextThemeExtension>()?.gridSelectorLabelStyle.copyWith(color: AppColors.night),
                        ),
                      ],
                    ),
                  ),
                  ...brands.map(
                    (brand) => FormBuilderFieldOption(
                      value: brand.id!,
                      child: Row(
                        children: [
                          brand.image != null && brand.image!.isNotEmpty
                              ? Image(
                                  image: NetworkImage(brand.image!),
                                  height: 18,
                                  errorBuilder: (context, error, stackTrace) => Text(
                                    brand.name,
                                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.gridSelectorLabelStyle.copyWith(color: AppColors.night),
                                  ),
                                )
                              : Text(
                                  brand.name,
                                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.gridSelectorLabelStyle.copyWith(color: AppColors.night),
                                ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
