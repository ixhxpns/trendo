import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/preferences/preferences_cubit.dart';
import 'package:trendo/src/bloc/preferences/preferences_state.dart';
import 'package:trendo/src/bloc/shopping/shopping_cubit.dart';
import 'package:trendo/src/bloc/shopping/shopping_state.dart';
import 'package:trendo/src/domain/models/dtos/shopping_dto.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_subcategory_entity.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/country_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/button_wrapper/bottom_sheet_button_wrapper_widget.dart';
import 'package:trendo/src/ui/widgets/divider/settings_divider.dart';
import 'package:trendo/src/ui/widgets/form_fields/decorated_selector_option/decorated_selector_option.dart';
import 'package:trendo/src/ui/widgets/form_fields/grid_selector/grid_selector_widget.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/shopping/shopping_item_card_widget.dart';

final class ShoppingCategoryScreen extends StatelessWidget {
  const ShoppingCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<PreferencesCubit>().getColors();
    context.read<ShoppingCubit>().initShoppingCategoryState();
    return Scaffold(
      appBar: AppBar(
        title: BlocSelector<ShoppingCubit, ShoppingState, ShoppingDto?>(
          selector: (state) => state.filterParams,
          builder: (context, params) => Text(params != null ? params.category : ''),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Padding(
          //   padding: const EdgeInsets.only(left: 16, top: 8, right: 16, bottom: 16),
          //   child: CustomSearchBarWidget(
          //     onSearch: (query) {},
          //   ),
          // ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultScreenPadding.left, vertical: 16),
            child: Row(
              spacing: 8,
              children: [
                BlocBuilder<ShoppingCubit, ShoppingState>(
                  buildWhen: (previous, current) => previous.productSubcategories != current.productSubcategories || previous.filterParams != current.filterParams,
                  builder: (context, state) => _ShoppingFilterActionChipWidget(
                    label: state.filterParams != null && state.filterParams!.subcategory.isEmpty ? context.l10n.category : state.filterParams!.subcategory,
                    onTap: () => OverlayService.showBottomSheet(
                      context: context,
                      children: [
                        Expanded(
                          child: _SubcategoriesBottomSheetWidget(
                            subcategories: state.productSubcategories,
                            initialValue: state.filterParams?.subcategory,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                BlocSelector<PreferencesCubit, PreferencesState, List<ProfilePreferencesEntity>>(
                  selector: (state) => state.colors,
                  builder: (context, colors) => BlocSelector<ShoppingCubit, ShoppingState, String>(
                    selector: (state) => state.filterParams?.color ?? '',
                    builder: (context, colorFilter) => _ShoppingFilterActionChipWidget(
                      label: colorFilter.isEmpty ? context.l10n.color : colorFilter,
                      onTap: () => OverlayService.showBottomSheet(
                        context: context,
                        children: [
                          Expanded(
                            child: _ColorBottomSheetWidget(
                              colors: colors.where((color) => color.name.toLowerCase() != 'other').toList(),
                              initialColor: colorFilter,
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
                BlocBuilder<ShoppingCubit, ShoppingState>(
                  buildWhen: (previous, current) => previous.filterParams != current.filterParams || previous.productBrands != current.productBrands,
                  builder: (context, state) => _ShoppingFilterActionChipWidget(
                    label: state.filterParams != null && state.filterParams!.brand.isEmpty ? context.l10n.brand : state.filterParams!.brand,
                    onTap: () => OverlayService.showBottomSheet(
                      context: context,
                      children: [
                        Expanded(
                          child: _BrandsBottomSheetWidget(
                            brands: state.productBrands.where((brand) => !brand.name.toLowerCase().contains('other')).toList(),
                            initialValue: state.filterParams?.brand,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                BlocSelector<ShoppingCubit, ShoppingState, RangeValues>(
                  selector: (state) => state.priceFilterValue,
                  builder: (context, range) => _ShoppingFilterActionChipWidget(
                    label: range == RangeValues(0, 0) ? context.l10n.price : '${range.start.toStringAsFixed(0)} - ${range.end.toStringAsFixed(0)}',
                    onTap: () => OverlayService.showBottomSheet(
                      context: context,
                      children: [
                        Expanded(child: _PriceBottomSheetWidget(values: range)),
                      ],
                    ),
                  ),
                ),
                BlocSelector<ShoppingCubit, ShoppingState, ShoppingCountry>(
                  selector: (state) => state.filterParams?.country ?? ShoppingCountry.germany,
                  builder: (context, country) => _ShoppingFilterActionChipWidget(
                    label: country.name,
                    onTap: () => OverlayService.showBottomSheet(
                      context: context,
                      children: [
                        Expanded(child: _CountriesBottomSheetWidget(initialValue: country)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SettingsDivider(),
          Expanded(
            child: ColoredBox(
              color: Theme.of(context).brightness == Brightness.light ? AppColors.seaSalt : AppColors.dark2500,
              child: BlocBuilder<ShoppingCubit, ShoppingState>(
                buildWhen: (previous, current) => previous.filteredProducts != current.filteredProducts || previous.gettingFilteredStatus != current.gettingFilteredStatus,
                builder: (context, state) => state.gettingFilteredStatus == GeneralStatus.loading
                    ? const ProgressLoaderWidget()
                    : GridView.count(
                        crossAxisCount: 2,
                        childAspectRatio: 0.8,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        padding: CustomLayoutPadding.defaultScreenPadding.copyWith(top: 24),
                        children: state.filteredProducts
                            .map(
                              (product) => ShoppingItemCardWidget(
                                product: product,
                                onFavouriteChanged: (isFavourite) {
                                  if (isFavourite) {
                                    if (product.id != null) {
                                      context.read<ShoppingCubit>().removeFavouriteProduct(product.id!);
                                    }
                                  } else {
                                    context.read<ShoppingCubit>().addFavouriteProduct(product);
                                  }
                                },
                              ),
                            )
                            .toList(),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _ShoppingFilterActionChipWidget extends StatelessWidget {
  const _ShoppingFilterActionChipWidget({required this.onTap, this.label = ''});

  final String label;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Row(
        spacing: 4,
        children: [Text(label), Icon(Icons.arrow_drop_down, color: Theme.of(context).brightness == Brightness.light ? AppColors.night : AppColors.dark200)],
      ),
      labelStyle: Theme.of(context).extension<CustomTextThemeExtension>()?.defaultLabel.copyWith(color: Theme.of(context).brightness == Brightness.light ? null : AppColors.dark200),
      onPressed: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      side: BorderSide(color: Theme.of(context).extension<IconColorsThemeExtension>()!.dark2300LightWhite!, width: 1),
      labelPadding: const EdgeInsets.only(left: 10, top: 0, right: 6, bottom: 0),
    );
  }
}

final class _ColorBottomSheetWidget extends StatefulWidget {
  const _ColorBottomSheetWidget({
    required this.colors,
    this.initialColor,
  });

  final List<ProfilePreferencesEntity> colors;
  final String? initialColor;

  @override
  State<_ColorBottomSheetWidget> createState() => _ColorBottomSheetWidgetState();
}

final class _ColorBottomSheetWidgetState extends State<_ColorBottomSheetWidget> {
  final _formKey = GlobalKey<FormBuilderState>();
  final String _colorFormFieldName = 'color';

  void _onColorChanged(String value) {
    context.read<ShoppingCubit>().filterParams = context.read<ShoppingCubit>().state.filterParams!.copyWith(color: value);
    context.read<ShoppingCubit>().getProductsByParams();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return FormBuilder(
      key: _formKey,
      onChanged: () => setState(() => _formKey.currentState!.save()),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
              child: GridSelectorWidget<String>(
                formKey: _colorFormFieldName,
                initialValue: widget.initialColor,
                fieldBuilder: (field) => widget.colors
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
                label: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(context.l10n.colors, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
                    TextButton(onPressed: () => _onColorChanged(''), child: Text(context.l10n.clear)),
                  ],
                ),
                isScrollable: true,
                validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
              ),
            ),
          ),
          const SizedBox(height: 6),
          BottomSheetButtonWrapperWidget(
            child: FilledButton(
              onPressed: _formKey.currentState?.fields[_colorFormFieldName]!.isValid ?? false
                  ? () {
                      final String value = _formKey.currentState!.fields[_colorFormFieldName]!.value;
                      _onColorChanged(value);
                    }
                  : null,
              child: Text(context.l10n.choose),
            ),
          ),
        ],
      ),
    );
  }
}

final class _SubcategoriesBottomSheetWidget extends StatefulWidget {
  const _SubcategoriesBottomSheetWidget({this.subcategories = const [], this.initialValue});

  final List<WardrobeSubcategoryEntity> subcategories;
  final String? initialValue;

  @override
  State<_SubcategoriesBottomSheetWidget> createState() => _SubcategoriesBottomSheetWidgetState();
}

final class _SubcategoriesBottomSheetWidgetState extends State<_SubcategoriesBottomSheetWidget> {
  final _formFieldKey = GlobalKey<FormBuilderFieldState>();

  void _onCategoryChanged(String value) {
    context.read<ShoppingCubit>().filterParams = context.read<ShoppingCubit>().state.filterParams!.copyWith(subcategory: value);
    context.read<ShoppingCubit>().getProductsByParams(isSubcategory: true);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final categoryOptions = widget.subcategories
        .map(
          (option) => FormBuilderFieldOption<String>(
            value: option.name,
            child: Text(
              option.name,
              style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoDescription,
            ),
          ),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.l10n.category, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
              TextButton(onPressed: () => _onCategoryChanged(''), child: Text(context.l10n.clear)),
            ],
          ),
        ),
        Expanded(
          child: FormBuilderRadioGroup<String>(
            key: _formFieldKey,
            name: 'category',
            options: categoryOptions,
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
            onPressed: _formFieldKey.currentState?.isValid ?? false ? () => _onCategoryChanged(_formFieldKey.currentState!.value) : null,
            child: Text(context.l10n.choose),
          ),
        ),
      ],
    );
  }
}

final class _BrandsBottomSheetWidget extends StatefulWidget {
  const _BrandsBottomSheetWidget({this.brands = const [], this.initialValue});

  final List<ProfilePreferencesEntity> brands;
  final String? initialValue;

  @override
  State<_BrandsBottomSheetWidget> createState() => _BrandsBottomSheetWidgetState();
}

final class _BrandsBottomSheetWidgetState extends State<_BrandsBottomSheetWidget> {
  final _formFieldKey = GlobalKey<FormBuilderFieldState>();

  void _onBrandChanged(String value) {
    context.read<ShoppingCubit>().filterParams = context.read<ShoppingCubit>().state.filterParams!.copyWith(brand: value);
    context.read<ShoppingCubit>().getProductsByParams();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final brandOptions = widget.brands
        .map(
          (option) => FormBuilderFieldOption<String>(
            value: option.name,
            child: Text(option.name, style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoDescription),
          ),
        )
        .toList();
    brandOptions.add(
      FormBuilderFieldOption<String>(
        value: context.l10n.otherBrands,
        child: Text(context.l10n.otherBrands, style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoDescription),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.l10n.brand, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
              TextButton(onPressed: () => _onBrandChanged(''), child: Text(context.l10n.clear)),
            ],
          ),
        ),
        Expanded(
          child: FormBuilderRadioGroup<String>(
            key: _formFieldKey,
            name: 'brand',
            options: brandOptions,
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
            onPressed: _formFieldKey.currentState?.isValid ?? false ? () => _onBrandChanged(_formFieldKey.currentState!.value) : null,
            child: Text(context.l10n.choose),
          ),
        ),
      ],
    );
  }
}

final class _PriceBottomSheetWidget extends StatefulWidget {
  const _PriceBottomSheetWidget({
    required this.values,
  });

  final RangeValues values;

  @override
  State<_PriceBottomSheetWidget> createState() => _PriceBottomSheetWidgetState();
}

final class _PriceBottomSheetWidgetState extends State<_PriceBottomSheetWidget> {
  void _onRangeSet(RangeValues? values) {
    if (values == null) {
      context.read<ShoppingCubit>().priceFilterValue = const RangeValues(0, 0);
      context.read<ShoppingCubit>().getProductsByParams();
    } else {
      context.read<ShoppingCubit>().priceFilterValue = values;
      context.read<ShoppingCubit>().getProductsByParams();
    }
    context.pop();
  }

  late RangeValues range;

  @override
  void initState() {
    range = widget.values;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.price,
                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle,
                  ),
                  Text(
                    '\$${range.start.toStringAsFixed(0)} - \$${range.end.toStringAsFixed(0)}',
                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointDescription,
                  )
                ],
              ),
              TextButton(onPressed: () => _onRangeSet(null), child: Text(context.l10n.clear)),
            ],
          ),
        ),
        Expanded(
          child: RangeSlider(
            values: range,
            onChanged: (x) {
              setState(() {
                range = x;
              });
            },
            min: 0,
            max: 1000,
            divisions: 100,
          ),
        ),
        BottomSheetButtonWrapperWidget(
          child: FilledButton(
            onPressed: () => _onRangeSet(range),
            child: Text(context.l10n.choose),
          ),
        ),
      ],
    );
  }
}

final class _CountriesBottomSheetWidget extends StatefulWidget {
  const _CountriesBottomSheetWidget({this.initialValue});

  final ShoppingCountry? initialValue;

  @override
  State<_CountriesBottomSheetWidget> createState() => _CountriesBottomSheetWidgetState();
}

final class _CountriesBottomSheetWidgetState extends State<_CountriesBottomSheetWidget> {
  final List<ShoppingCountry> _countries = ShoppingCountry.values;
  final _formFieldKey = GlobalKey<FormBuilderFieldState>();

  void _onCountryChanged(ShoppingCountry value) {
    context.read<ShoppingCubit>().filterParams = context.read<ShoppingCubit>().state.filterParams!.copyWith(country: value);
    context.read<ShoppingCubit>().getProductsByParams();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final countryOptions = _countries
        .map(
          (option) => FormBuilderFieldOption<ShoppingCountry>(
            value: option,
            child: Text(
              option.name,
              style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoDescription,
            ),
          ),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
          child: Text(context.l10n.country, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
        ),
        Expanded(
          child: FormBuilderRadioGroup<ShoppingCountry>(
            key: _formFieldKey,
            name: 'country',
            options: countryOptions,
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
            onPressed: _formFieldKey.currentState?.isValid ?? false ? () => _onCountryChanged(_formFieldKey.currentState!.value) : null,
            child: Text(context.l10n.choose),
          ),
        ),
      ],
    );
  }
}
