import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/bloc/auth/auth_state.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/domain/models/dtos/profile_update_dto.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/enums/gender_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/mixins/password_validator_mixin.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/form_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/privacy_policy/privacy_policy_widget.dart';

final class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

final class _RegistrationScreenState extends State<RegistrationScreen> with PasswordValidatorMixin {
  final _formKey = GlobalKey<FormBuilderState>();

  bool obscureText = true;

  ProfileUpdateDto? _getProfileDto(GlobalKey<FormBuilderState> registrationForm) {
    if (registrationForm.currentState != null && registrationForm.currentState!.saveAndValidate()) {
      final formValues = registrationForm.currentState!.value;
      return ProfileUpdateDto(
        firstName: formValues[SignUpFormKeys.firstName],
        lastName: formValues[SignUpFormKeys.lastName],
        gender: formValues[SignUpFormKeys.gender],
        email: formValues[SignUpFormKeys.email],
        height: formValues[SignUpFormKeys.height],
      );
    }
    return null;
  }

  void _goToPreferences() {
    FocusManager.instance.primaryFocus?.unfocus();
    context.goNamed(AppRouterLinks.profilePreferencesStart.name);
  }

  @override
  Widget build(BuildContext context) {
    final genderOptions = Gender.values
        .map((gender) => FormBuilderFieldOption(
              value: gender.value,
              child: Padding(
                padding: const EdgeInsets.only(right: 14.0),
                child: Text(gender.label, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
              ),
            ))
        .toList();
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthCubit, AuthState>(
          listenWhen: (previous, current) => previous.registrationStatus != current.registrationStatus,
          listener: (context, state) {
            if (state.registrationStatus == AuthStatus.authenticated) {
              _goToPreferences();
            }
          },
        ),
        BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) => previous.updatingProfileStatus != current.updatingProfileStatus,
          listener: (context, state) {
            if (state.updatingProfileStatus == GeneralStatus.success) {
              _goToPreferences();
            }
          },
        ),
      ],
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.createAccount),
          ),
          body: SafeArea(
            top: false,
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: CustomLayoutPadding.defaultScreenLargePadding,
                    child: BlocBuilder<ProfileCubit, ProfileState>(
                      buildWhen: (previous, current) => previous.currentProfile != current.currentProfile || previous.updatingProfileStatus != current.updatingProfileStatus,
                      builder: (context, state) {
                        final profile = state.currentProfile;
                        final profileUpdating = state.updatingProfileStatus == GeneralStatus.loading;
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FormBuilder(
                              key: _formKey,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    spacing: 16,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        spacing: 6,
                                        children: [
                                          Text(
                                            context.l10n.firstName,
                                            style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                                          ),
                                          FormBuilderTextField(
                                            name: SignUpFormKeys.firstName,
                                            initialValue: profile?.firstName ?? '',
                                            textInputAction: TextInputAction.next,
                                            textCapitalization: TextCapitalization.words,
                                            keyboardType: TextInputType.text,
                                            decoration: InputDecoration(
                                              hintText: context.l10n.enterYourFirstName,
                                              border: Theme.of(context).brightness == Brightness.light ? null : OutlineInputBorder(borderSide: BorderSide.none),
                                            ),
                                            autovalidateMode: AutovalidateMode.onUserInteraction,
                                            validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        spacing: 6,
                                        children: [
                                          Text(
                                            context.l10n.lastName,
                                            style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                                          ),
                                          FormBuilderTextField(
                                            name: SignUpFormKeys.lastName,
                                            initialValue: profile?.lastName ?? '',
                                            textInputAction: TextInputAction.next,
                                            textCapitalization: TextCapitalization.words,
                                            keyboardType: TextInputType.text,
                                            decoration: InputDecoration(
                                              hintText: context.l10n.enterYourLastName,
                                              border: Theme.of(context).brightness == Brightness.light ? null : OutlineInputBorder(borderSide: BorderSide.none),
                                            ),
                                            autovalidateMode: AutovalidateMode.onUserInteraction,
                                            validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        spacing: 6,
                                        children: [
                                          Text(
                                            context.l10n.height,
                                            style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                                          ),
                                          FormBuilderTextField(
                                            name: SignUpFormKeys.height,
                                            initialValue: profile?.height ?? '',
                                            textInputAction: TextInputAction.next,
                                            keyboardType: TextInputType.number,
                                            decoration: InputDecoration(
                                              hintText: context.l10n.enterYourHeight,
                                              border: Theme.of(context).brightness == Brightness.light ? null : OutlineInputBorder(borderSide: BorderSide.none),
                                            ),
                                            autovalidateMode: AutovalidateMode.onUserInteraction,
                                            validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        spacing: 6,
                                        children: [
                                          Text(
                                            context.l10n.gender,
                                            style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                                          ),
                                          FormBuilderRadioGroup(
                                            name: SignUpFormKeys.gender,
                                            options: genderOptions,
                                            initialValue: profile?.gender,
                                            validator: FormBuilderValidators.required(errorText: context.l10n.requiredField),
                                            activeColor: Theme.of(context).brightness == Brightness.light ? AppColors.jet : AppColors.dark2400,
                                            itemDecoration: BoxDecoration(
                                              borderRadius: CustomFormTheme.lightOutlinedInputBorder.borderRadius,
                                              border: Theme.of(context).brightness == Brightness.light ? Border.fromBorderSide(CustomFormTheme.lightOutlinedInputBorder.borderSide) : null,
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
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        spacing: 6,
                                        children: [
                                          Text(
                                            context.l10n.email,
                                            style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                                          ),
                                          FormBuilderTextField(
                                            name: SignUpFormKeys.email,
                                            initialValue: profile?.email ?? '',
                                            enabled: profile == null,
                                            textInputAction: TextInputAction.next,
                                            keyboardType: TextInputType.emailAddress,
                                            decoration: InputDecoration(
                                              hintText: context.l10n.enterYourEmail,
                                              border: Theme.of(context).brightness == Brightness.light ? null : OutlineInputBorder(borderSide: BorderSide.none),
                                            ),
                                            autovalidateMode: AutovalidateMode.onUserInteraction,
                                            validator: FormBuilderValidators.compose([
                                              FormBuilderValidators.required(errorText: context.l10n.requiredField),
                                              FormBuilderValidators.email(errorText: context.l10n.wrongEmailFormat),
                                            ]),
                                          ),
                                        ],
                                      ),
                                      profile == null
                                          ? Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              spacing: 6,
                                              children: [
                                                Text(
                                                  context.l10n.password,
                                                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                                                ),
                                                BlocSelector<AuthCubit, AuthState, bool>(
                                                  selector: (state) => state.registrationStatus == AuthStatus.loading,
                                                  builder: (context, isLoading) => FormBuilderTextField(
                                                    name: SignUpFormKeys.password,
                                                    textInputAction: TextInputAction.done,
                                                    keyboardType: TextInputType.text,
                                                    obscureText: obscureText,
                                                    decoration: InputDecoration(
                                                      hintText: context.l10n.enterPassword,
                                                      border: Theme.of(context).brightness == Brightness.light ? null : OutlineInputBorder(borderSide: BorderSide.none),
                                                      suffixIcon: IconButton(
                                                        icon: Icon(
                                                          obscureText ? Icons.visibility : Icons.visibility_off,
                                                        ),
                                                        onPressed: () {
                                                          setState(() {
                                                            obscureText = !obscureText;
                                                          });
                                                        },
                                                      ),
                                                    ),
                                                    autovalidateMode: AutovalidateMode.onUserInteraction,
                                                    validator: validatePassword,
                                                    onSubmitted: isLoading ? null : (_) => context.read<AuthCubit>().signUp(_formKey),
                                                  ),
                                                ),
                                              ],
                                            )
                                          : const SizedBox(),
                                      PrivacyPolicyWidget(),
                                      const SizedBox(height: 20),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            profile == null
                                ? BlocSelector<AuthCubit, AuthState, bool>(
                                    selector: (state) => state.registrationStatus == AuthStatus.loading,
                                    builder: (context, isLoading) => FilledButton(
                                      onPressed: isLoading ? null : () => context.read<AuthCubit>().signUp(_formKey),
                                      child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.createAccount),
                                    ),
                                  )
                                : FilledButton(
                                    onPressed: profileUpdating
                                        ? null
                                        : () {
                                            final profileDto = _getProfileDto(_formKey);
                                            if (profileDto != null) {
                                              context.read<ProfileCubit>().updateProfile(profileDto);
                                            }
                                          },
                                    child: profileUpdating ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.confirm),
                                  ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
