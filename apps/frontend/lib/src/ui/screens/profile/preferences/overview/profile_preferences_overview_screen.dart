import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/preferences/preferences_cubit.dart';
import 'package:trendo/src/bloc/preferences/preferences_state.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/domain/models/dtos/new_password_dto.dart';
import 'package:trendo/src/domain/models/dtos/profile_update_dto.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/auth_provider_enum.dart';
import 'package:trendo/src/enums/data_source_enum.dart';
import 'package:trendo/src/enums/gender_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/mixins/gender_mixin.dart';
import 'package:trendo/src/helpers/mixins/password_validator_mixin.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/form_theme.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/button_wrapper/bottom_sheet_button_wrapper_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/aesthetic/aesthetic_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/body_type/body_type_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/brand_recommendation/brand_recommendation_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/child_theme/child_theme_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/clothing_style/clothing_style_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/color_and_pattern/color_and_pattern_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/color_type/color_type_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/cultural_clothing/cultural_clothing_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/lifestyle/lifestyle_profile_preferences_widget.dart';
import 'package:trendo/src/ui/widgets/profile_preferences/upload_full_height_photo/upload_full_height_photo_widget.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';

final class ProfilePreferencesOverviewScreen extends StatelessWidget with GenderMixin {
  const ProfilePreferencesOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<PreferencesCubit>().getAllPreferences(getChildThemes: context.read<ProfileCubit>().state.currentProfile!.isChild);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.profilePreferences),
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        buildWhen: (previous, current) => previous.myProfile != current.myProfile || previous.currentProfile != current.currentProfile,
        builder: (context, state) {
          final parentProfile = state.myProfile;
          final currentProfile = state.currentProfile;
          if (currentProfile != null && parentProfile != null) {
            final String fullName = '${currentProfile.firstName} ${currentProfile.lastName ?? ''}';
            final Gender gender = parseGenderString(currentProfile.gender);
            final List<Widget> colorWidgets = (currentProfile.colors ?? []).map((color) => _PreferencesCircleWidget(child: ColoredBox(color: color!.color!))).toList();
            final List<Widget> patternWidgets = (currentProfile.patterns ?? [])
                .map((color) => _PreferencesCircleWidget(
                      child: Image.network(
                        color!.image!,
                        errorBuilder: (context, error, stackTrace) => const Placeholder(color: AppColors.red),
                      ),
                    ))
                .toList();
            return RefreshIndicator(
              onRefresh: () => context.read<ProfileCubit>().getCurrentProfile(getParentAlso: true),
              displacement: 50,
              edgeOffset: 12,
              color: AppColors.white,
              backgroundColor: AppColors.blue,
              child: ListView(
                padding: CustomLayoutPadding.defaultScreenPadding,
                children: [
                  Text(
                    context.l10n.personalInformation,
                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.gridSelectorLabelStyle,
                  ),
                  const SizedBox(height: 24),
                  _PreferencesCardWidget(
                    title: context.l10n.name,
                    subtitle: Text(fullName),
                    onTap: () => OverlayService.showBottomSheet(context: context, children: [
                      _EditProfileNameBottomSheetWidget(initialValue: fullName),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  _PreferencesCardWidget(
                    title: context.l10n.gender,
                    subtitle: Text(gender.label),
                    disabled: true,
                    onTap: () => OverlayService.showBottomSheet(context: context, children: [_EditProfileGenderBottomSheetWidget(initialValue: gender.value)]),
                  ),
                  const SizedBox(height: 16),
                  _PreferencesCardWidget(
                    title: context.l10n.email,
                    subtitle: Text(parentProfile.email),
                    disabled: currentProfile.isChild || parentProfile.signupProvider != AuthProvider.local.name,
                    onTap: () => OverlayService.showBottomSheet(context: context, children: [_EditProfileEmailBottomSheetWidget(initialValue: parentProfile.email)]),
                  ),
                  const SizedBox(height: 16),
                  _PreferencesCardWidget(
                    title: context.l10n.password,
                    subtitle: Text('•••••••••'),
                    disabled: currentProfile.isChild || parentProfile.signupProvider != AuthProvider.local.name,
                    onTap: () => OverlayService.showBottomSheet(context: context, children: [_EditProfilePasswordBottomSheetWidget()]),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    context.l10n.preferences,
                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.gridSelectorLabelStyle,
                  ),
                  const SizedBox(height: 24),
                  currentProfile.isChild
                      ? const SizedBox()
                      : _PreferencesCardWidget(
                          title: context.l10n.bodyType,
                          subtitle: Text(currentProfile.bodyShape ?? context.l10n.none),
                          onTap: () =>
                              OverlayService.showBottomSheet(context: context, children: [_EditProfileBodyTypeBottomSheetWidget(initialValue: currentProfile.bodyShape)]),
                        ),
                  SizedBox(height: currentProfile.isChild ? 0 : 16),
                  _PreferencesCardWidget(
                    title: context.l10n.colorType,
                    subtitle: BlocBuilder<PreferencesCubit, PreferencesState>(
                      buildWhen: (previous, current) =>
                          previous.eyeColors != current.eyeColors || previous.skinColors != current.skinColors || previous.hairColors != current.hairColors,
                      builder: (context, state) {
                        final List<Widget> colorWidgets = [];
                        if (currentProfile.eyeColor != null) {
                          try {
                            final eyeColor = state.eyeColors.firstWhere((color) => color.name == currentProfile.eyeColor);
                            colorWidgets.add(
                              _PreferencesCircleWidget(
                                child: SvgPicture.network(
                                  eyeColor.image!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Placeholder(color: AppColors.red),
                                ),
                              ),
                            );
                          } catch (_) {}
                        }
                        if (currentProfile.skinColor != null) {
                          try {
                            final skinColor = state.skinColors.firstWhere((color) => color.name == currentProfile.skinColor);
                            colorWidgets.add(_PreferencesCircleWidget(child: ColoredBox(color: skinColor.color!)));
                          } catch (_) {}
                        }
                        if (currentProfile.hairColor != null) {
                          try {
                            final hairColor = state.hairColors.firstWhere((color) => color.name == currentProfile.hairColor);
                            colorWidgets.add(_PreferencesCircleWidget(child: ColoredBox(color: hairColor.color!)));
                          } catch (_) {}
                        }
                        return Row(spacing: 8, children: colorWidgets);
                      },
                    ),
                    onTap: () => OverlayService.showBottomSheet(context: context, children: [
                      _EditProfileColorTypesBottomSheetWidget(
                        initialEyesColor: currentProfile.eyeColor,
                        initialSkinColor: currentProfile.skinColor,
                        initialHairColor: currentProfile.hairColor,
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  _PreferencesCardWidget(
                    title: context.l10n.preferredColorsAndPatterns,
                    subtitle: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [...colorWidgets, ...patternWidgets],
                    ),
                    onTap: () => OverlayService.showBottomSheet(context: context, children: [
                      _EditProfileColorPatternsBottomSheetWidget(
                        initialColors: currentProfile.colors?.map((item) => item!.id!).toList() ?? const [],
                        initialPatterns: currentProfile.patterns?.map((item) => item!.id!).toList() ?? const [],
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  _PreferencesCardWidget(
                    title: context.l10n.colorsToAvoid,
                    subtitle: Text(context.l10n.none),
                    onTap: () {},
                  ),
                  const SizedBox(height: 16),
                  _PreferencesCardWidget(
                    title: context.l10n.lifestyleNeeds,
                    subtitle: Text(currentProfile.lifestyle ?? context.l10n.none),
                    onTap: () => OverlayService.showBottomSheet(context: context, children: [
                      _EditProfileLifestyleBottomSheetWidget(initialLifestyles: currentProfile.lifestyle),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  currentProfile.isChild
                      ? _PreferencesCardWidget(
                          title: context.l10n.preferredCharactersOrThemes,
                          subtitle: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: currentProfile.childThemes != null
                                ? currentProfile.childThemes!
                                    .map((style) => _PreferencesCircleWidget(
                                          child: SvgPicture.network(
                                            style!.image!,
                                            colorFilter:
                                                ColorFilter.mode(Theme.of(context).brightness == Brightness.light ? AppColors.night : AppColors.white, BlendMode.srcIn),
                                            errorBuilder: (context, error, stackTrace) => const Placeholder(color: AppColors.red),
                                          ),
                                        ))
                                    .toList()
                                : [],
                          ),
                          onTap: () => OverlayService.showBottomSheet(context: context, children: [
                            _EditChildThemesBottomSheetWidget(initialThemes: currentProfile.childThemes?.map((item) => item!.id!).toList() ?? const []),
                          ]),
                        )
                      : _PreferencesCardWidget(
                          title: context.l10n.preferredClothingStyle,
                          subtitle: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: currentProfile.styles != null
                                ? currentProfile.styles!
                                    .map((style) => _PreferencesCircleWidget(
                                          child: SvgPicture.network(
                                            style!.image!,
                                            colorFilter:
                                                ColorFilter.mode(Theme.of(context).brightness == Brightness.light ? AppColors.night : AppColors.white, BlendMode.srcIn),
                                            errorBuilder: (context, error, stackTrace) => const Placeholder(color: AppColors.red),
                                          ),
                                        ))
                                    .toList()
                                : [],
                          ),
                          onTap: () => OverlayService.showBottomSheet(context: context, children: [
                            _EditProfileClothingStylesBottomSheetWidget(initialStyles: currentProfile.styles?.map((item) => item!.id!).toList() ?? const []),
                          ]),
                        ),
                  SizedBox(height: currentProfile.isChild ? 0 : 16),
                  currentProfile.isChild
                      ? const SizedBox()
                      : _PreferencesCardWidget(
                          title: context.l10n.favouriteAesthetic,
                          subtitle: Text(currentProfile.aesthetics != null ? currentProfile.aesthetics!.map((item) => item!.name).join(', ') : ''),
                          onTap: () => OverlayService.showBottomSheet(context: context, children: [
                            _EditProfileAestheticsBottomSheetWidget(initialAesthetics: currentProfile.aesthetics?.map((item) => item!.id!).toList() ?? const []),
                          ]),
                        ),
                  const SizedBox(height: 16),
                  _PreferencesCardWidget(
                    title: context.l10n.brandsYouWantUsToRecommend,
                    subtitle: Text(currentProfile.brands != null ? currentProfile.brands!.map((item) => item!.name).join(', ') : ''),
                    onTap: () => OverlayService.showBottomSheet(context: context, children: [
                      _EditProfileBrandsBottomSheetWidget(initialBrands: currentProfile.brands?.map((item) => item!.id!).toList() ?? const []),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  _PreferencesCardWidget(
                    title: context.l10n.height,
                    subtitle: Text(currentProfile.height ?? context.l10n.none),
                    onTap: () => OverlayService.showBottomSheet(context: context, children: [
                      _EditProfileHeightBottomSheetWidget(initialValue: currentProfile.heightNum.toString()),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  _PreferencesCardWidget(
                    title: context.l10n.fullLengthPhoto,
                    subtitle: currentProfile.fullHeightPhoto != null
                        ? ConstrainedBox(
                            constraints: BoxConstraints(maxHeight: 50, maxWidth: 50),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Image.network(
                                currentProfile.fullHeightPhoto!,
                                fit: BoxFit.contain,
                              ),
                            ),
                          )
                        : Text(context.l10n.none),
                    onTap: () => OverlayService.showBottomSheet(context: context, children: [
                      _EditProfileFullHeightPhotoBottomSheetWidget(initialPhoto: currentProfile.fullHeightPhoto),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  _PreferencesCardWidget(
                    title: context.l10n.culturalPreferences,
                    subtitle: Text(currentProfile.cultural ?? context.l10n.none),
                    onTap: () => OverlayService.showBottomSheet(context: context, children: [
                      _EditProfileCulturalClothingBottomSheetWidget(initialCulturalClothing: currentProfile.cultural),
                    ]),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          }
          return const ProgressLoaderWidget();
        },
      ),
    );
  }
}

final class _PreferencesCardWidget extends StatelessWidget {
  const _PreferencesCardWidget({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.disabled = false,
  });

  final String title;
  final Widget subtitle;
  final bool disabled;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(title),
        titleTextStyle: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointDescription,
        subtitle: Padding(padding: const EdgeInsets.only(top: 8), child: subtitle),
        subtitleTextStyle: Theme.of(context).extension<CustomTextThemeExtension>()?.label,
        trailing: Builder(
          builder: (context) {
            final iconColor = Theme.of(context).extension<IconColorsThemeExtension>()?.darkBlueLightNull;
            final ColorFilter? filter = iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null;
            return SvgPicture.asset(
              AppIcons.pencil,
              colorFilter: filter,
            );
          },
        ),
        minVerticalPadding: 16,
        onTap: disabled ? null : onTap,
      ),
    );
  }
}

final class _PreferencesCircleWidget extends StatelessWidget {
  const _PreferencesCircleWidget({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipOval(child: SizedBox(width: 24, height: 24, child: child));
  }
}

final class _EditProfileNameBottomSheetWidget extends StatelessWidget {
  _EditProfileNameBottomSheetWidget({required this.initialValue});

  final _formFieldKey = GlobalKey<FormBuilderFieldState>();
  final String initialValue;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.updatingProfileStatus != current.updatingProfileStatus,
      listener: (context, state) {
        if (state.updatingProfileStatus == GeneralStatus.success) {
          context.pop();
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
            child: Text(context.l10n.name, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultBottomSheetChildPadding.left, vertical: 24),
            child: FormBuilderTextField(
              key: _formFieldKey,
              name: ProfileUpdateFormKeys.name,
              initialValue: initialValue,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.text,
              decoration: InputDecoration(hintText: context.l10n.nameLastName, errorMaxLines: 2),
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(errorText: context.l10n.requiredField),
                FormBuilderValidators.firstName(
                  regex: RegExp('^[A-Za-z-]+ [A-Za-z-]+\$'),
                  errorText: 'Enter the first and last name using only letters and space between them',
                ),
              ]),
              onSubmitted: (value) {
                if (_formFieldKey.currentState?.isValid ?? false) {
                  final parts = value!.split(' ');
                  final firstName = parts[0];
                  final lastName = parts[1];
                  context.read<ProfileCubit>().updateProfile(ProfileUpdateDto(firstName: firstName, lastName: lastName));
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

final class _EditProfileEmailBottomSheetWidget extends StatelessWidget {
  _EditProfileEmailBottomSheetWidget({required this.initialValue});

  final _formFieldKey = GlobalKey<FormBuilderFieldState>();
  final String initialValue;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.updatingProfileStatus != current.updatingProfileStatus,
      listener: (context, state) {
        if (state.updatingProfileStatus == GeneralStatus.success) {
          context.pop();
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
            child: Text(context.l10n.email, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultBottomSheetChildPadding.left, vertical: 24),
            child: FormBuilderTextField(
              key: _formFieldKey,
              name: ProfileUpdateFormKeys.email,
              initialValue: initialValue,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.text,
              decoration: InputDecoration(hintText: context.l10n.enterYourEmail, errorMaxLines: 2),
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(errorText: context.l10n.requiredField),
                FormBuilderValidators.email(errorText: context.l10n.wrongEmailFormat),
              ]),
              onSubmitted: (value) {
                if (_formFieldKey.currentState?.isValid ?? false) {
                  context.read<ProfileCubit>().updateProfile(ProfileUpdateDto(email: value));
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

final class _EditProfilePasswordBottomSheetWidget extends StatelessWidget with PasswordValidatorMixin {
  _EditProfilePasswordBottomSheetWidget();

  final _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.updatingProfileStatus != current.updatingProfileStatus,
      listener: (context, state) {
        if (state.updatingProfileStatus == GeneralStatus.success) {
          context.pop();
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
            child: Text(context.l10n.password, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultBottomSheetChildPadding.left, vertical: 24),
            child: FormBuilder(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUnfocus,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.l10n.currentPassword, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
                  const SizedBox(height: 6),
                  FormBuilderTextField(
                    name: ProfileUpdateFormKeys.currentPassword,
                    textInputAction: TextInputAction.next,
                    keyboardType: TextInputType.text,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    obscureText: true,
                    validator: validatePassword,
                  ),
                  const SizedBox(height: 12),
                  Text(context.l10n.createNewPassword, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
                  FormBuilderTextField(
                    name: ProfileUpdateFormKeys.newPassword,
                    textInputAction: TextInputAction.done,
                    keyboardType: TextInputType.text,
                    obscureText: true,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: validatePassword,
                    onSubmitted: (value) {
                      if (_formKey.currentState?.saveAndValidate() ?? false) {
                        final formValue = _formKey.currentState!.value;
                        final passwordDto = NewPasswordDto(
                          oldPassword: formValue[ProfileUpdateFormKeys.currentPassword],
                          newPassword: formValue[ProfileUpdateFormKeys.newPassword],
                          confirmPassword: formValue[ProfileUpdateFormKeys.newPassword],
                        );
                        context.read<ProfileCubit>().changePassword(passwordDto);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _EditProfileGenderBottomSheetWidget extends StatefulWidget {
  const _EditProfileGenderBottomSheetWidget({required this.initialValue});

  final String initialValue;

  @override
  State<_EditProfileGenderBottomSheetWidget> createState() => _EditProfileGenderBottomSheetWidgetState();
}

class _EditProfileGenderBottomSheetWidgetState extends State<_EditProfileGenderBottomSheetWidget> {
  final _formFieldKey = GlobalKey<FormBuilderFieldState>();

  List<FormBuilderFieldOption<String>> _genderOptions = [];

  @override
  Widget build(BuildContext context) {
    _genderOptions = Gender.values
        .map((gender) => FormBuilderFieldOption(
              value: gender.value,
              child: Padding(
                padding: const EdgeInsets.only(right: 14.0),
                child: Text(gender.label, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
              ),
            ))
        .toList();

    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.updatingProfileStatus != current.updatingProfileStatus,
      listener: (context, state) {
        if (state.updatingProfileStatus == GeneralStatus.success) {
          context.pop();
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
            child: Text(context.l10n.gender, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultBottomSheetChildPadding.left, vertical: 24),
            child: FormBuilderRadioGroup<String>(
              key: _formFieldKey,
              name: ProfileUpdateFormKeys.gender,
              options: _genderOptions,
              initialValue: widget.initialValue,
              validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
              activeColor: AppColors.jet,
              itemDecoration: BoxDecoration(
                borderRadius: CustomFormTheme.lightOutlinedInputBorder.borderRadius,
                border: Border.fromBorderSide(CustomFormTheme.lightOutlinedInputBorder.borderSide),
              ),
              decoration: const InputDecoration(
                border: OutlineInputBorder(borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide.none),
                errorBorder: OutlineInputBorder(borderSide: BorderSide.none),
                contentPadding: EdgeInsets.zero,
              ),
              wrapSpacing: 8,
              wrapAlignment: WrapAlignment.spaceBetween,
            ),
          ),
          BottomSheetButtonWrapperWidget(
            child: BlocSelector<ProfileCubit, ProfileState, bool>(
              selector: (state) => state.updatingProfileStatus == GeneralStatus.loading,
              builder: (context, isLoading) => FilledButton(
                onPressed: isLoading
                    ? null
                    : () {
                        if (_formFieldKey.currentState?.isValid ?? false) {
                          context.read<ProfileCubit>().updateProfile(ProfileUpdateDto(gender: _formFieldKey.currentState!.value));
                        }
                      },
                child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.set),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _EditProfileBodyTypeBottomSheetWidget extends StatelessWidget {
  _EditProfileBodyTypeBottomSheetWidget({this.initialValue});

  final _formKey = GlobalKey<FormBuilderState>();
  final String? initialValue;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.updatingProfileStatus != current.updatingProfileStatus,
      listener: (context, state) {
        if (state.updatingProfileStatus == GeneralStatus.success) {
          context.pop();
        }
      },
      child: Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Padding(
                  padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(bottom: 24),
                  child: FormBuilder(
                    key: _formKey,
                    child: BodyTypeProfilePreferencesWidget(initialValue: initialValue, bottomSheetMode: true),
                  ),
                ),
              ),
            ),
            BottomSheetButtonWrapperWidget(
              child: BlocSelector<ProfileCubit, ProfileState, bool>(
                selector: (state) => state.updatingProfileStatus == GeneralStatus.loading,
                builder: (context, isLoading) => FilledButton(
                    onPressed: isLoading
                        ? null
                        : () => context.read<PreferencesCubit>().updateProfileBodyType(
                              profileForm: _formKey,
                              updateProfile: (dto) => context.read<ProfileCubit>().updateProfile(dto),
                            ),
                    child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.set)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _EditProfileColorTypesBottomSheetWidget extends StatelessWidget {
  _EditProfileColorTypesBottomSheetWidget({this.initialEyesColor, this.initialSkinColor, this.initialHairColor});

  final _formKey = GlobalKey<FormBuilderState>();
  final String? initialEyesColor;
  final String? initialSkinColor;
  final String? initialHairColor;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.updatingProfileStatus != current.updatingProfileStatus,
      listener: (context, state) {
        if (state.updatingProfileStatus == GeneralStatus.success) {
          context.pop();
        }
      },
      child: Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
                  child: FormBuilder(
                    key: _formKey,
                    child: ColorTypeProfilePreferencesWidget(
                      initialEyesColor: initialEyesColor,
                      initialSkinColor: initialSkinColor,
                      initialHairColor: initialHairColor,
                      bottomSheetMode: true,
                    ),
                  ),
                ),
              ),
            ),
            BottomSheetButtonWrapperWidget(
              child: BlocSelector<ProfileCubit, ProfileState, bool>(
                selector: (state) => state.updatingProfileStatus == GeneralStatus.loading,
                builder: (context, isLoading) => FilledButton(
                    onPressed: isLoading
                        ? null
                        : () => context.read<PreferencesCubit>().updateProfileColorTypes(
                              profileForm: _formKey,
                              updateProfile: (dto) => context.read<ProfileCubit>().updateProfile(dto),
                            ),
                    child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.set)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _EditProfileColorPatternsBottomSheetWidget extends StatelessWidget {
  _EditProfileColorPatternsBottomSheetWidget({required this.initialColors, required this.initialPatterns});

  final _formKey = GlobalKey<FormBuilderState>();
  final List<int> initialColors;
  final List<int> initialPatterns;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PreferencesCubit, PreferencesState>(
      listenWhen: (previous, current) => previous.updatingStatus != current.updatingStatus,
      listener: (context, state) {
        if (state.updatingStatus == GeneralStatus.success) {
          context.read<ProfileCubit>().getCurrentProfile(getFrom: DataSource.storage);
          context.pop();
        }
      },
      child: Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
                  child: FormBuilder(
                    key: _formKey,
                    child: ColorAndPatternProfilePreferencesWidget(initialColors: initialColors, initialPatterns: initialPatterns, bottomSheetMode: true),
                  ),
                ),
              ),
            ),
            BottomSheetButtonWrapperWidget(
              child: BlocSelector<PreferencesCubit, PreferencesState, bool>(
                selector: (state) => state.updatingStatus == GeneralStatus.loading,
                builder: (context, isLoading) => FilledButton(
                  onPressed: isLoading ? null : () => context.read<PreferencesCubit>().updateProfileColorPatterns(_formKey),
                  child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.set),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _EditProfileClothingStylesBottomSheetWidget extends StatelessWidget {
  _EditProfileClothingStylesBottomSheetWidget({required this.initialStyles});

  final _formKey = GlobalKey<FormBuilderState>();
  final List<int> initialStyles;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PreferencesCubit, PreferencesState>(
      listenWhen: (previous, current) => previous.updatingStatus != current.updatingStatus,
      listener: (context, state) {
        if (state.updatingStatus == GeneralStatus.success) {
          context.read<ProfileCubit>().getCurrentProfile(getFrom: DataSource.storage);
          context.pop();
        }
      },
      child: Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
                  child: FormBuilder(
                    key: _formKey,
                    child: ClothingStyleProfilePreferencesWidget(initialClothingStyles: initialStyles, bottomSheetMode: true),
                  ),
                ),
              ),
            ),
            BottomSheetButtonWrapperWidget(
              child: BlocSelector<PreferencesCubit, PreferencesState, bool>(
                selector: (state) => state.updatingStatus == GeneralStatus.loading,
                builder: (context, isLoading) => FilledButton(
                  onPressed: isLoading ? null : () => context.read<PreferencesCubit>().updateProfileClothingStyles(_formKey),
                  child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.set),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _EditChildThemesBottomSheetWidget extends StatelessWidget {
  _EditChildThemesBottomSheetWidget({required this.initialThemes});

  final _formKey = GlobalKey<FormBuilderState>();
  final List<int> initialThemes;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PreferencesCubit, PreferencesState>(
      listenWhen: (previous, current) => previous.updatingStatus != current.updatingStatus,
      listener: (context, state) {
        if (state.updatingStatus == GeneralStatus.success) {
          context.read<ProfileCubit>().getCurrentProfile(getFrom: DataSource.storage);
          context.pop();
        }
      },
      child: Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
                  child: FormBuilder(
                    key: _formKey,
                    child: ChildThemeProfilePreferencesWidget(initialThemes: initialThemes, bottomSheetMode: true),
                  ),
                ),
              ),
            ),
            BottomSheetButtonWrapperWidget(
              child: BlocSelector<PreferencesCubit, PreferencesState, bool>(
                selector: (state) => state.updatingStatus == GeneralStatus.loading,
                builder: (context, isLoading) => FilledButton(
                  onPressed: isLoading ? null : () => context.read<PreferencesCubit>().updateChildProfileThemes(_formKey),
                  child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.set),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _EditProfileAestheticsBottomSheetWidget extends StatelessWidget {
  _EditProfileAestheticsBottomSheetWidget({required this.initialAesthetics});

  final _formKey = GlobalKey<FormBuilderState>();
  final List<int> initialAesthetics;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PreferencesCubit, PreferencesState>(
      listenWhen: (previous, current) => previous.updatingStatus != current.updatingStatus,
      listener: (context, state) {
        if (state.updatingStatus == GeneralStatus.success) {
          context.read<ProfileCubit>().getCurrentProfile(getFrom: DataSource.storage);
          context.pop();
        }
      },
      child: Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
                  child: FormBuilder(
                    key: _formKey,
                    child: AestheticProfilePreferencesWidget(initialAesthetic: initialAesthetics, bottomSheetMode: true),
                  ),
                ),
              ),
            ),
            BottomSheetButtonWrapperWidget(
              child: BlocSelector<PreferencesCubit, PreferencesState, bool>(
                selector: (state) => state.updatingStatus == GeneralStatus.loading,
                builder: (context, isLoading) => FilledButton(
                  onPressed: isLoading ? null : () => context.read<PreferencesCubit>().updateProfileAesthetics(_formKey),
                  child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.set),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _EditProfileBrandsBottomSheetWidget extends StatelessWidget {
  _EditProfileBrandsBottomSheetWidget({required this.initialBrands});

  final _formKey = GlobalKey<FormBuilderState>();
  final List<int> initialBrands;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PreferencesCubit, PreferencesState>(
      listenWhen: (previous, current) => previous.updatingStatus != current.updatingStatus,
      listener: (context, state) {
        if (state.updatingStatus == GeneralStatus.success) {
          context.read<ProfileCubit>().getCurrentProfile(getFrom: DataSource.storage);
          context.pop();
        }
      },
      child: Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
                  child: FormBuilder(
                    key: _formKey,
                    child: BrandRecommendationProfilePreferencesWidget(initialBrands: initialBrands, bottomSheetMode: true),
                  ),
                ),
              ),
            ),
            BottomSheetButtonWrapperWidget(
              child: BlocSelector<PreferencesCubit, PreferencesState, bool>(
                selector: (state) => state.updatingStatus == GeneralStatus.loading,
                builder: (context, isLoading) => FilledButton(
                  onPressed: isLoading ? null : () => context.read<PreferencesCubit>().updateProfileBrands(_formKey),
                  child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.set),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _EditProfileHeightBottomSheetWidget extends StatelessWidget {
  _EditProfileHeightBottomSheetWidget({this.initialValue});

  final _formFieldKey = GlobalKey<FormBuilderFieldState>();
  final String? initialValue;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.updatingProfileStatus != current.updatingProfileStatus,
      listener: (context, state) {
        if (state.updatingProfileStatus == GeneralStatus.success) {
          context.pop();
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
            child: Text(context.l10n.height, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultBottomSheetChildPadding.left, vertical: 24),
            child: FormBuilderTextField(
              key: _formFieldKey,
              name: ProfileUpdateFormKeys.height,
              initialValue: initialValue,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.numberWithOptions(),
              decoration: InputDecoration(hintText: context.l10n.height, errorMaxLines: 2),
              validator: FormBuilderValidators.compose([
                FormBuilderValidators.required(errorText: context.l10n.requiredField),
              ]),
            ),
          ),
          BottomSheetButtonWrapperWidget(
            child: BlocSelector<ProfileCubit, ProfileState, bool>(
              selector: (state) => state.updatingProfileStatus == GeneralStatus.loading,
              builder: (context, isLoading) => FilledButton(
                onPressed: isLoading
                    ? null
                    : () {
                        if (_formFieldKey.currentState?.isValid ?? false) {
                          context.read<ProfileCubit>().updateProfile(ProfileUpdateDto(height: _formFieldKey.currentState!.value));
                        }
                      },
                child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.set),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _EditProfileLifestyleBottomSheetWidget extends StatelessWidget {
  _EditProfileLifestyleBottomSheetWidget({this.initialLifestyles});

  final _formKey = GlobalKey<FormBuilderState>();
  final String? initialLifestyles;

  @override
  Widget build(BuildContext context) {
    final List<String> initialValue = initialLifestyles?.split(',') ?? [];
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.updatingProfileStatus != current.updatingProfileStatus,
      listener: (context, state) {
        if (state.updatingProfileStatus == GeneralStatus.success) {
          context.pop();
        }
      },
      child: Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Padding(
                  padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(bottom: 24),
                  child: FormBuilder(
                    key: _formKey,
                    child: LifestyleProfilePreferencesWidget(initialValue: initialValue, bottomSheetMode: true),
                  ),
                ),
              ),
            ),
            BottomSheetButtonWrapperWidget(
              child: BlocSelector<ProfileCubit, ProfileState, bool>(
                selector: (state) => state.updatingProfileStatus == GeneralStatus.loading,
                builder: (context, isLoading) => FilledButton(
                    onPressed: isLoading
                        ? null
                        : () => context.read<PreferencesCubit>().updateProfileLifestyle(
                              profileForm: _formKey,
                              updateProfile: (dto) => context.read<ProfileCubit>().updateProfile(dto),
                            ),
                    child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.set)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _EditProfileCulturalClothingBottomSheetWidget extends StatelessWidget {
  _EditProfileCulturalClothingBottomSheetWidget({this.initialCulturalClothing});

  final _formKey = GlobalKey<FormBuilderState>();
  final String? initialCulturalClothing;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.updatingProfileStatus != current.updatingProfileStatus,
      listener: (context, state) {
        if (state.updatingProfileStatus == GeneralStatus.success) {
          context.pop();
        }
      },
      child: Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Padding(
                  padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(bottom: 24),
                  child: FormBuilder(
                    key: _formKey,
                    child: CulturalClothingProfilePreferencesWidget(initialValue: initialCulturalClothing, bottomSheetMode: true),
                  ),
                ),
              ),
            ),
            BottomSheetButtonWrapperWidget(
              child: BlocSelector<ProfileCubit, ProfileState, bool>(
                selector: (state) => state.updatingProfileStatus == GeneralStatus.loading,
                builder: (context, isLoading) => FilledButton(
                    onPressed: isLoading
                        ? null
                        : () => context.read<PreferencesCubit>().updateProfileCulturalClothing(
                              profileForm: _formKey,
                              updateProfile: (dto) => context.read<ProfileCubit>().updateProfile(dto),
                            ),
                    child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.set)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _EditProfileFullHeightPhotoBottomSheetWidget extends StatelessWidget {
  _EditProfileFullHeightPhotoBottomSheetWidget({this.initialPhoto});

  final _formKey = GlobalKey<FormBuilderState>();
  final String? initialPhoto;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.updatingProfileStatus != current.updatingProfileStatus,
      listener: (context, state) {
        if (state.updatingProfileStatus == GeneralStatus.success) {
          context.pop();
        }
      },
      child: Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Padding(
                  padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(bottom: 24),
                  child: FormBuilder(
                    key: _formKey,
                    child: UploadFullHeightPhotoWidget(initialPhoto: initialPhoto, bottomSheetMode: true),
                  ),
                ),
              ),
            ),
            BottomSheetButtonWrapperWidget(
              child: BlocSelector<ProfileCubit, ProfileState, bool>(
                selector: (state) => state.updatingProfileStatus == GeneralStatus.loading,
                builder: (context, isLoading) => FilledButton(
                    onPressed: isLoading
                        ? null
                        : () => context.read<PreferencesCubit>().updateProfileFullHeightPhoto(
                              profileForm: _formKey,
                              updateProfile: (dto) => context.read<ProfileCubit>().updateProfile(dto),
                            ),
                    child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.set)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
