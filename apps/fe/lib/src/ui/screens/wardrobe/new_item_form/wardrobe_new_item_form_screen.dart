import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/preferences/preferences_cubit.dart';
import 'package:trendo/src/bloc/preferences/preferences_state.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_state.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/domain/models/dtos/wardrobe_new_item_dto.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_subcategory_entity.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/mixins/select_form_options_mixin.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/button_wrapper/bottom_sheet_button_wrapper_widget.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/form_fields/bottom_sheet_picker_field/bottom_sheet_picker_field_widget.dart';
import 'package:trendo/src/ui/widgets/form_fields/decorated_selector_option/decorated_selector_option.dart';
import 'package:trendo/src/ui/widgets/form_fields/grid_selector/grid_selector_widget.dart';

final class WardrobeNewItemFormScreen extends StatelessWidget {
  WardrobeNewItemFormScreen({super.key, int? itemId}) : _itemId = itemId;

  final _formKey = GlobalKey<FormBuilderState>();
  final int? _itemId;

  void _initState(BuildContext context) {
    context.read<WardrobeCubit>().initNewItemFormScreenState(_itemId);
    if (context.read<PreferencesCubit>().state.colors.isEmpty) {
      context.read<PreferencesCubit>().getColors();
    }
    if (context.read<PreferencesCubit>().state.patterns.isEmpty) {
      context.read<PreferencesCubit>().getPatterns();
    }
  }

  @override
  Widget build(BuildContext context) {
    _initState(context);
    final WardrobeNewItemDto newItemDraft = context.read<WardrobeCubit>().state.newProfileItemDraft!;
    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: BlocListener<WardrobeCubit, WardrobeState>(
        listenWhen: (previous, current) =>
            previous.savingNewProfileItemStatus != current.savingNewProfileItemStatus || previous.updatingProfileItemStatus != current.updatingProfileItemStatus,
        listener: (context, state) {
          if (state.savingNewProfileItemStatus == GeneralStatus.success) {
            context.read<WardrobeCubit>().getProfileItemCategories();
            context.read<WardrobeCubit>().getProfileItems();
            context.goNamed(AppRouterLinks.wardrobeItemDetails.name, pathParameters: {'id': state.profileItemDetails!.id.toString()});
          } else if (state.updatingProfileItemStatus == GeneralStatus.success) {
            context.pop();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(newItemDraft.name),
          ),
          body: ColoredBox(
            color: Theme.of(context).brightness == Brightness.light ? AppColors.seaSalt : AppColors.dark2500,
            child: SingleChildScrollView(
              child: Padding(
                padding: CustomLayoutPadding.defaultScreenPadding.copyWith(top: 24),
                child: FormBuilder(
                  key: _formKey,
                  child: Column(
                    spacing: 16,
                    children: [
                      AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxWidth: 400),
                          clipBehavior: Clip.hardEdge,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: AppColors.flashWhite),
                          child: Image.network(newItemDraft.image, fit: BoxFit.cover),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 6,
                              children: [
                                Text(context.l10n.itemName, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
                                FormBuilderTextField(
                                  name: WardrobeNewItemFormKeys.name,
                                  initialValue: newItemDraft.name,
                                  validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                      // Row(
                      //   children: [
                      //     Expanded(
                      //       child: Column(
                      //         crossAxisAlignment: CrossAxisAlignment.start,
                      //         spacing: 6,
                      //         children: [
                      //           Text(context.l10n.itemDescription, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
                      //           FormBuilderTextField(
                      //             name: WardrobeNewItemFormKeys.description,
                      //             initialValue: state.newItemDraft?.description,
                      //             maxLines: 3,
                      //             validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
                      //           ),
                      //         ],
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 6,
                              children: [
                                Text(context.l10n.category, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
                                BlocSelector<WardrobeCubit, WardrobeState, List<WardrobeSubcategoryEntity>>(
                                  selector: (state) => state.allSubcategories,
                                  builder: (context, subcategories) => BottomSheetPickerFieldWidget<int>(
                                    formKey: WardrobeNewItemFormKeys.subcategoryId,
                                    initialValue: newItemDraft.subcategoryId,
                                    validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
                                    onPickerOpen: () => [
                                      Expanded(
                                        child: _CategoryBottomSheetWidget(
                                          subcategories: subcategories,
                                          initialValue: _formKey.currentState?.fields[WardrobeNewItemFormKeys.subcategoryId]?.value,
                                        ),
                                      ),
                                    ],
                                    onSelect: (value) {
                                      if (value != null && subcategories.isNotEmpty) {
                                        final selectedSubcategory = subcategories.firstWhere(
                                          (element) => element.id == value,
                                          orElse: () => WardrobeSubcategoryEntity(id: 0, name: ''),
                                        );
                                        return selectedSubcategory.name;
                                      }
                                      return '';
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 6,
                              children: [
                                Text(context.l10n.color, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
                                BlocSelector<PreferencesCubit, PreferencesState, List<ProfilePreferencesEntity>>(
                                  selector: (state) => state.colors,
                                  builder: (context, colors) => BottomSheetPickerFieldWidget<List<int>>(
                                    formKey: WardrobeNewItemFormKeys.colors,
                                    initialValue: newItemDraft.colorIds,
                                    validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
                                    onPickerOpen: () => [
                                      Expanded(
                                        child: _ColorBottomSheetWidget(
                                          colors: colors,
                                          initialColors: _formKey.currentState?.fields[WardrobeNewItemFormKeys.colors]!.value,
                                        ),
                                      ),
                                    ],
                                    onSelect: (value) {
                                      if (value != null && colors.isNotEmpty) {
                                        final selectedColors = colors.where((element) => value.contains(element.id)).map((e) => e.name).toList();
                                        return selectedColors.join(', ');
                                      }
                                      return '';
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 6,
                              children: [
                                Text(context.l10n.pattern, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
                                BlocSelector<PreferencesCubit, PreferencesState, List<ProfilePreferencesEntity>>(
                                  selector: (state) => state.patterns,
                                  builder: (context, patterns) => BottomSheetPickerFieldWidget<String>(
                                    formKey: WardrobeNewItemFormKeys.pattern,
                                    initialValue: newItemDraft.pattern,
                                    validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
                                    onPickerOpen: () => [
                                      Expanded(
                                        child: _PatternBottomSheetWidget(
                                          patterns: patterns,
                                          initialPattern: _formKey.currentState?.fields[WardrobeNewItemFormKeys.pattern]!.value,
                                        ),
                                      ),
                                    ],
                                    onSelect: (value) {
                                      return value ?? '';
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: _itemId == null
                  ? BlocSelector<WardrobeCubit, WardrobeState, GeneralStatus>(
                      selector: (state) => state.savingNewProfileItemStatus,
                      builder: (context, status) => FilledButton(
                        onPressed: status == GeneralStatus.loading ? null : () => context.read<WardrobeCubit>().saveNewProfileItem(_formKey),
                        child: status == GeneralStatus.loading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.confirm),
                      ),
                    )
                  : BlocSelector<WardrobeCubit, WardrobeState, GeneralStatus>(
                      selector: (state) => state.updatingProfileItemStatus,
                      builder: (context, status) => FilledButton(
                        onPressed: status == GeneralStatus.loading ? null : () => context.read<WardrobeCubit>().updateProfileItem(_formKey, _itemId),
                        child: status == GeneralStatus.loading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.confirm),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _CategoryBottomSheetWidget extends StatefulWidget {
  const _CategoryBottomSheetWidget({
    required this.subcategories,
    required this.initialValue,
  });

  final List<WardrobeSubcategoryEntity> subcategories;
  final int? initialValue;

  @override
  State<_CategoryBottomSheetWidget> createState() => _CategoryBottomSheetWidgetState();
}

final class _CategoryBottomSheetWidgetState extends State<_CategoryBottomSheetWidget> {
  final _formKey = GlobalKey<FormBuilderState>();
  final String _categoryFormFieldName = 'categoryBottomSheet';

  @override
  Widget build(BuildContext context) {
    final List<FormBuilderFieldOption<int>> categoryOptions = widget.subcategories
        .map((option) => FormBuilderFieldOption<int>(
              value: option.id,
              child: Text(option.name),
            ))
        .toList();
    return FormBuilder(
      key: _formKey,
      onChanged: () => setState(() => _formKey.currentState!.saveAndValidate()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
            child: Text(context.l10n.category, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
          ),
          Expanded(
            child: FormBuilderRadioGroup<int>(
              name: _categoryFormFieldName,
              options: categoryOptions,
              initialValue: widget.initialValue,
              validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
              decoration: InputDecoration(
                border: const OutlineInputBorder(borderSide: BorderSide.none),
                enabledBorder: const OutlineInputBorder(borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.only(top: 16, right: 16, bottom: 4, left: 2),
                isCollapsed: true,
                isDense: true,
              ),
              orientation: OptionsOrientation.vertical,
            ),
          ),
          BottomSheetButtonWrapperWidget(
            child: FilledButton(
              onPressed: _formKey.currentState?.fields[_categoryFormFieldName]!.isValid ?? false
                  ? () => context.pop(_formKey.currentState!.fields[_categoryFormFieldName]!.value)
                  : null,
              child: Text(context.l10n.choose),
            ),
          ),
        ],
      ),
    );
  }
}

final class _ColorBottomSheetWidget extends StatefulWidget {
  const _ColorBottomSheetWidget({
    required this.colors,
    this.initialColors = const [],
  });

  final List<ProfilePreferencesEntity> colors;
  final List<int> initialColors;

  @override
  State<_ColorBottomSheetWidget> createState() => _ColorBottomSheetWidgetState();
}

final class _ColorBottomSheetWidgetState extends State<_ColorBottomSheetWidget> with SelectFormOptionsMixin {
  final _formKey = GlobalKey<FormBuilderState>();
  final String _colorFormFieldName = 'colorBottomSheet';

  @override
  Widget build(BuildContext context) {
    return FormBuilder(
      key: _formKey,
      onChanged: () => setState(() => _formKey.currentState!.saveAndValidate()),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
              child: GridSelectorWidget<List<int>>(
                formKey: _colorFormFieldName,
                initialValue: widget.initialColors,
                fieldBuilder: (field) => widget.colors
                    .map(
                      (option) => GestureDetector(
                        onTap: () {
                          selectOptions(option: option.id!, field: field);
                        },
                        child: DecoratedSelectorOption(
                          title: option.name,
                          color: option.color,
                          isSelected: field.value?.contains(option.id) ?? false,
                        ),
                      ),
                    )
                    .toList(),
                label: Text(context.l10n.colors, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
                isScrollable: true,
                validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
              ),
            ),
          ),
          const SizedBox(height: 6),
          BottomSheetButtonWrapperWidget(
            child: FilledButton(
              onPressed: _formKey.currentState?.fields[_colorFormFieldName]!.isValid ?? false
                  ? () => context.pop(_formKey.currentState!.fields[_colorFormFieldName]!.value)
                  : null,
              child: Text(context.l10n.choose),
            ),
          ),
        ],
      ),
    );
  }
}

final class _PatternBottomSheetWidget extends StatefulWidget {
  const _PatternBottomSheetWidget({
    required this.patterns,
    this.initialPattern,
  });

  final String? initialPattern;
  final List<ProfilePreferencesEntity> patterns;

  @override
  State<_PatternBottomSheetWidget> createState() => _PatternBottomSheetWidgetState();
}

final class _PatternBottomSheetWidgetState extends State<_PatternBottomSheetWidget> {
  final _formKey = GlobalKey<FormBuilderState>();
  final String _patternFormFieldName = 'patternBottomSheet';

  @override
  Widget build(BuildContext context) {
    return FormBuilder(
      key: _formKey,
      onChanged: () => setState(() => _formKey.currentState!.saveAndValidate()),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
              child: GridSelectorWidget<String>(
                formKey: _patternFormFieldName,
                fieldBuilder: (field) => widget.patterns
                    .map(
                      (option) => GestureDetector(
                        onTap: () {
                          field.didChange(option.name);
                        },
                        child: DecoratedSelectorOption(
                          title: option.name,
                          image: option.image,
                          isSelected: field.value == option.name,
                        ),
                      ),
                    )
                    .toList(),
                initialValue: widget.initialPattern,
                isScrollable: true,
                label: Text(context.l10n.pattern, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
                validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
              ),
            ),
          ),
          const SizedBox(height: 6),
          BottomSheetButtonWrapperWidget(
            child: FilledButton(
              onPressed: _formKey.currentState?.fields[_patternFormFieldName]!.isValid ?? false
                  ? () => context.pop(_formKey.currentState!.fields[_patternFormFieldName]!.value)
                  : null,
              child: Text(context.l10n.choose),
            ),
          ),
        ],
      ),
    );
  }
}
