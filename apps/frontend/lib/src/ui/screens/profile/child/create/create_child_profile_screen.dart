import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_cubit.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/bloc/shopping/shopping_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/domain/models/dtos/update_child_profile_dto.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/gender_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/form_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/privacy_policy/privacy_policy_widget.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';

final class CreateChildProfileScreen extends StatefulWidget {
  const CreateChildProfileScreen({super.key});

  @override
  State<CreateChildProfileScreen> createState() => _CreateChildProfileScreenState();
}

final class _CreateChildProfileScreenState extends State<CreateChildProfileScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  List<FormBuilderFieldOption<String>> _genderOptions = [];

  @override
  Widget build(BuildContext context) {
    _genderOptions = Gender.values
        .map((gender) => FormBuilderFieldOption(
              value: gender.value,
              child: Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Text(gender.label, style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle),
              ),
            ))
        .toList();
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.creatingChildProfileStatus != current.creatingChildProfileStatus,
      listener: (context, state) {
        if (state.creatingChildProfileStatus == GeneralStatus.success) {
          context.read<ProfileCubit>().resetState(clearStorage: false);
          context.read<WardrobeCubit>().resetState(clearStorage: false);
          context.read<InspirationCubit>().resetState();
          context.read<AiStylistCubit>().resetState();
          context.read<ShoppingCubit>().resetState();
          context.goNamed(AppRouterLinks.profilePreferencesStart.name);
        } else if (state.creatingChildProfileStatus == GeneralStatus.forbidden) {
          OverlayService.showToastNotification(message: context.l10n.youCannotDoThisSubscriptionExpired, type: ToastificationType.error);
          // Get my profile to check the subscription
          context.read<ProfileCubit>().getMyProfile();
          context.pop();
        }
      },
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.settingChildAccount),
          ),
          body: SafeArea(
            top: false,
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: CustomLayoutPadding.defaultScreenLargePadding,
                    child: Column(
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
                                        context.l10n.whatsYourChildName,
                                        style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                                      ),
                                      FormBuilderTextField(
                                        name: ChildProfileCreateFormKey.firstName,
                                        textInputAction: TextInputAction.newline,
                                        keyboardType: TextInputType.text,
                                        decoration: InputDecoration(hintText: context.l10n.enterTheirName),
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
                                        context.l10n.childGender,
                                        style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                                      ),
                                      FormBuilderRadioGroup(
                                        name: ChildProfileCreateFormKey.gender,
                                        options: _genderOptions,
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
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    spacing: 6,
                                    children: [
                                      Text(
                                        context.l10n.childAge,
                                        style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                                      ),
                                      FormBuilderTextField(
                                        name: ChildProfileCreateFormKey.age,
                                        textInputAction: TextInputAction.done,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(hintText: context.l10n.enterTheirAge),
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        validator: FormBuilderValidators.compose([
                                          FormBuilderValidators.required(errorText: context.l10n.requiredField),
                                          FormBuilderValidators.positiveNumber(errorText: context.l10n.ageCannotBeLessThanZero),
                                        ]),
                                      ),
                                    ],
                                  ),
                                  PrivacyPolicyWidget(),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ],
                          ),
                        ),
                        BlocSelector<ProfileCubit, ProfileState, bool>(
                          selector: (state) => state.creatingChildProfileStatus == GeneralStatus.loading,
                          builder: (context, isLoading) => FilledButton(
                            onPressed: isLoading
                                ? null
                                : () {
                                    if (_formKey.currentState?.saveAndValidate() ?? false) {
                                      final value = _formKey.currentState!.value;
                                      final UpdateChildProfileDto dto = UpdateChildProfileDto(
                                        firstName: value[ChildProfileCreateFormKey.firstName],
                                        gender: value[ChildProfileCreateFormKey.gender],
                                        age: int.tryParse(value[ChildProfileCreateFormKey.age]),
                                      );
                                      context.read<ProfileCubit>().createChild(dto);
                                      FocusManager.instance.primaryFocus?.unfocus();
                                    }
                                  },
                            child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.setChildAccount),
                          ),
                        ),
                      ],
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
