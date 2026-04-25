import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:trendo/src/bloc/preferences/preferences_cubit.dart';
import 'package:trendo/src/bloc/preferences/preferences_state.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/constants/general_constants.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/mixins/select_form_options_mixin.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/ui/widgets/form_fields/grid_selector/grid_selector_widget.dart';

final class AestheticProfilePreferencesWidget extends StatelessWidget with SelectFormOptionsMixin {
  const AestheticProfilePreferencesWidget({super.key, this.initialAesthetic = const [], this.bottomSheetMode = false});

  final List<int> initialAesthetic;
  final bool bottomSheetMode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.whichSubstyleDoYouFeelMostConnectedTo,
          style: bottomSheetMode ? Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle : Theme.of(context).extension<CustomTextThemeExtension>()?.profilePreferencesTitleStyle,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.chooseUpOptions(GeneralConstants.maxAestheticOptionsCount),
          style: Theme.of(context).extension<CustomTextThemeExtension>()?.grayText,
        ),
        const SizedBox(height: 24),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BlocSelector<PreferencesCubit, PreferencesState, List<ProfilePreferencesEntity>>(
              selector: (state) => state.aesthetics,
              builder: (context, aestheticOptions) => GridSelectorWidget<List<int>>(
                formKey: ProfilePreferencesFormKeys.aesthetic,
                initialValue: initialAesthetic,
                fieldBuilder: (field) => aestheticOptions
                    .map(
                      (option) => _AestheticCard(
                        image: option.image!,
                        title: option.name,
                        isSelected: field.value?.contains(option.id!) ?? false,
                        tapCallback: () => selectOptions(option: option.id!, field: field, maxOptionsCount: GeneralConstants.maxAestheticOptionsCount),
                      ),
                    )
                    .toList(),
                childAspectRatio: 155 / 200,
                validator: FormBuilderValidators.required(errorText: context.l10n.pleaseChooseSomething),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

final class _AestheticCard extends StatelessWidget {
  const _AestheticCard({
    required this.image,
    required this.title,
    required this.isSelected,
    required this.tapCallback,
  });

  final String image;
  final String title;
  final bool isSelected;
  final void Function() tapCallback;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: Stack(
        alignment: AlignmentDirectional.bottomStart,
        children: [
          Positioned.fill(
            child: Image(
              image: NetworkImage(image),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => ColoredBox(color: AppColors.flashWhite)
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) => SizedBox(
              height: constraints.maxHeight / 2,
              width: constraints.maxWidth,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    tileMode: TileMode.clamp,
                    colors: <Color>[
                      AppColors.black.withValues(alpha: 0),
                      AppColors.black,
                    ],
                  ),
                ),
              ),
            ),
          ),
          isSelected
              ? SizedBox.expand(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      border: Border.all(color: AppColors.blue, width: 3),
                    ),
                  ),
                )
              : SizedBox(),
          Padding(
            padding: const EdgeInsets.only(right: 6, bottom: 8, left: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
                IconButton(
                  onPressed: tapCallback,
                  icon: SvgPicture.asset(
                    isSelected ? AppIcons.checkmarkFilled : AppIcons.plusFilled,
                    width: 24,
                    height: 24,
                    colorFilter: ColorFilter.mode(
                      isSelected ? AppColors.blue : AppColors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                  padding: EdgeInsets.zero,
                  visualDensity: const VisualDensity(horizontal: VisualDensity.minimumDensity, vertical: VisualDensity.minimumDensity),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
