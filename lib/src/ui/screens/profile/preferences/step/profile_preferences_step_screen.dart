import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/preferences/preferences_cubit.dart';
import 'package:trendo/src/bloc/preferences/preferences_state.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_step_entity.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/enums/profile_preferences_screen_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/child_theme/child_theme_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/cultural_clothing/cultural_clothing_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/lifestyle/lifestyle_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/upload_full_height_photo/upload_full_height_photo_widget.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/aesthetic/aesthetic_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/body_type/body_type_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/brand_recommendation/brand_recommendation_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/clothing_style/clothing_style_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/color_and_pattern/color_and_pattern_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/color_type/color_type_profile_preferences_widget.dart';

final class ProfilePreferencesStepScreen extends StatefulWidget {
  const ProfilePreferencesStepScreen({super.key, required this.step});

  final int step;

  @override
  State<ProfilePreferencesStepScreen> createState() => _ProfilePreferencesStepScreenState();
}

final class _ProfilePreferencesStepScreenState extends State<ProfilePreferencesStepScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  late final int _totalSteps;
  late final bool _isChild;
  final List<ProfilePreferencesStepEntity> _preferencesWidgets = [
    ProfilePreferencesStepEntity(widget: (_) => const BodyTypeProfilePreferencesWidget(), widgetName: ProfilePreferencesScreen.bodyType),
    ProfilePreferencesStepEntity(widget: (_) => const ColorTypeProfilePreferencesWidget(), widgetName: ProfilePreferencesScreen.colorType),
    ProfilePreferencesStepEntity(widget: (_) => const ColorAndPatternProfilePreferencesWidget(), widgetName: ProfilePreferencesScreen.colorPattern),
    ProfilePreferencesStepEntity(widget: (_) => const ColorAndPatternProfilePreferencesWidget(isAvoidMode: true), widgetName: ProfilePreferencesScreen.avoidColorPattern),
    ProfilePreferencesStepEntity(widget: (_) => const ClothingStyleProfilePreferencesWidget(), widgetName: ProfilePreferencesScreen.clothingStyle),
    ProfilePreferencesStepEntity(widget: (_) => const AestheticProfilePreferencesWidget(), widgetName: ProfilePreferencesScreen.aesthetic),
    ProfilePreferencesStepEntity(widget: (_) => const LifestyleProfilePreferencesWidget(), widgetName: ProfilePreferencesScreen.lifestyle),
    ProfilePreferencesStepEntity(widget: (_) => const CulturalClothingProfilePreferencesWidget(), widgetName: ProfilePreferencesScreen.culturalClothing),
    ProfilePreferencesStepEntity(widget: (_) => const BrandRecommendationProfilePreferencesWidget(), widgetName: ProfilePreferencesScreen.brandRecommendation),
    ProfilePreferencesStepEntity(widget: (_) => const UploadFullHeightPhotoWidget(), widgetName: ProfilePreferencesScreen.uploadPhoto),
  ];

  final List<ProfilePreferencesStepEntity> _childPreferencesWidgets = [
    ProfilePreferencesStepEntity(widget: (String? childName) => ColorTypeProfilePreferencesWidget(childName: childName), widgetName: ProfilePreferencesScreen.colorType),
    ProfilePreferencesStepEntity(
        widget: (String? childName) => ColorAndPatternProfilePreferencesWidget(childName: childName), widgetName: ProfilePreferencesScreen.colorPattern),
    ProfilePreferencesStepEntity(widget: (_) => const ChildThemeProfilePreferencesWidget(), widgetName: ProfilePreferencesScreen.charactersThemes),
    ProfilePreferencesStepEntity(widget: (_) => const BrandRecommendationProfilePreferencesWidget(), widgetName: ProfilePreferencesScreen.brandRecommendation),
  ];

  void _updateProfilePreferences(GlobalKey<FormBuilderState> profileForm, ProfilePreferencesScreen preferenceName) {
    switch (preferenceName) {
      case ProfilePreferencesScreen.bodyType:
        context.read<PreferencesCubit>().updateProfileBodyType(profileForm: profileForm, updateProfile: (dto) => context.read<ProfileCubit>().updateProfile(dto));
        break;
      case ProfilePreferencesScreen.colorType:
        context.read<PreferencesCubit>().updateProfileColorTypes(profileForm: profileForm, updateProfile: (dto) => context.read<ProfileCubit>().updateProfile(dto));
        break;
      case ProfilePreferencesScreen.colorPattern:
        context.read<PreferencesCubit>().updateProfileColorPatterns(profileForm);
        break;
      case ProfilePreferencesScreen.clothingStyle:
        context.read<PreferencesCubit>().updateProfileClothingStyles(profileForm);
        break;
      case ProfilePreferencesScreen.aesthetic:
        context.read<PreferencesCubit>().updateProfileAesthetics(profileForm);
        break;
      case ProfilePreferencesScreen.brandRecommendation:
        context.read<PreferencesCubit>().updateProfileBrands(profileForm);
        break;
      case ProfilePreferencesScreen.charactersThemes:
        context.read<PreferencesCubit>().updateChildProfileThemes(profileForm);
        break;
      case ProfilePreferencesScreen.avoidColorPattern:
        _goToNextScreen();
        break;
      case ProfilePreferencesScreen.lifestyle:
        context.read<PreferencesCubit>().updateProfileLifestyle(profileForm: profileForm, updateProfile: (dto) => context.read<ProfileCubit>().updateProfile(dto));
        break;
      case ProfilePreferencesScreen.culturalClothing:
        context.read<PreferencesCubit>().updateProfileCulturalClothing(profileForm: profileForm, updateProfile: (dto) => context.read<ProfileCubit>().updateProfile(dto));
        break;
      case ProfilePreferencesScreen.uploadPhoto:
        context.read<PreferencesCubit>().updateProfileFullHeightPhoto(profileForm: profileForm, updateProfile: (dto) => context.read<ProfileCubit>().updateProfile(dto));
        break;
    }
  }

  void _goToNextScreen() {
    if (widget.step > 0 && widget.step < _totalSteps) {
      context.pushNamed(AppRouterLinks.profilePreferencesStep.name, pathParameters: {'step': '${widget.step + 1}'});
    } else {
      context.goNamed(AppRouterLinks.profilePreferencesFinish.name);
    }
  }

  @override
  void initState() {
    super.initState();
    _isChild = context.read<ProfileCubit>().state.currentProfile?.isChild ?? false;
    _totalSteps = _isChild ? _childPreferencesWidgets.length : _preferencesWidgets.length;
  }

  @override
  Widget build(BuildContext context) {
    final int stepIndex = widget.step > 0 && widget.step <= _totalSteps ? widget.step - 1 : 0;
    final currentPreferenceStep = _isChild ? _childPreferencesWidgets[stepIndex] : _preferencesWidgets[stepIndex];
    return MultiBlocListener(
      listeners: [
        BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) => previous.updatingProfileStatus != current.updatingProfileStatus,
          listener: (context, state) {
            if (state.updatingProfileStatus == GeneralStatus.success) {
              _goToNextScreen();
            }
          },
        ),
        BlocListener<PreferencesCubit, PreferencesState>(
          listenWhen: (previous, current) => previous.updatingStatus != current.updatingStatus,
          listener: (context, state) {
            if (state.updatingStatus == GeneralStatus.success) {
              _goToNextScreen();
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isChild ? context.l10n.childsPreferences : context.l10n.yourPreferences),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(16),
            child: Padding(
              padding: EdgeInsets.only(
                top: 0,
                right: CustomLayoutPadding.defaultScreenLargePadding.right,
                bottom: 6,
                left: CustomLayoutPadding.defaultScreenLargePadding.left,
              ),
              child: Row(
                spacing: 10,
                children: List.generate(
                  _totalSteps,
                  (int index) => Expanded(
                    child: SizedBox(
                      height: 4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          color: widget.step == index + 1 ? AppColors.blue : Theme.of(context).extension<IconColorsThemeExtension>()?.dark2300LightWhite,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Padding(
              padding: CustomLayoutPadding.defaultScreenLargePadding,
              child: FormBuilder(
                key: _formKey,
                child: Column(
                  children: [
                    BlocSelector<ProfileCubit, ProfileState, String>(
                      selector: (state) => state.currentProfile?.firstName ?? '',
                      builder: (context, username) => currentPreferenceStep.widget(username),
                    ),
                    const SizedBox(height: 33),
                    BlocSelector<ProfileCubit, ProfileState, bool>(
                      selector: (state) => state.updatingProfileStatus == GeneralStatus.loading,
                      builder: (context, profileUpdating) => BlocSelector<PreferencesCubit, PreferencesState, bool>(
                        selector: (state) => state.updatingStatus == GeneralStatus.loading,
                        builder: (context, preferencesUpdating) {
                          final bool isLoading = profileUpdating || preferencesUpdating;
                          return FilledButton(
                            onPressed: isLoading ? null : () => _updateProfilePreferences(_formKey, currentPreferenceStep.widgetName),
                            child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.next),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    BlocSelector<ProfileCubit, ProfileState, bool>(
                      selector: (state) => state.updatingProfileStatus == GeneralStatus.loading,
                      builder: (context, profileUpdating) => BlocSelector<PreferencesCubit, PreferencesState, bool>(
                        selector: (state) => state.updatingStatus == GeneralStatus.loading,
                        builder: (context, preferencesUpdating) {
                          final bool isLoading = profileUpdating || preferencesUpdating;
                          return TextButton(
                            onPressed: isLoading ? null : () => _goToNextScreen(),
                            child: Text(context.l10n.addLater),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
