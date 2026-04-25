import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/bloc/auth/auth_state.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/constants/general_constants.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/mixins/password_validator_mixin.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';

import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';

final class ResetPasswordNewPasswordScreen extends StatefulWidget {
  const ResetPasswordNewPasswordScreen({super.key});

  @override
  State<ResetPasswordNewPasswordScreen> createState() => _ResetPasswordNewPasswordScreenState();
}

class _ResetPasswordNewPasswordScreenState extends State<ResetPasswordNewPasswordScreen> with PasswordValidatorMixin {
  final _formKey = GlobalKey<FormBuilderState>();
  bool obscureText = true;

  @override
  Widget build(BuildContext context) {
    final TextStyle? passwordHintStyle = Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle.copyWith(fontWeight: FontWeight.w400);

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) => previous.resetPasswordStatus != current.resetPasswordStatus,
      listener: (context, state) {
        if (state.resetPasswordStatus == GeneralStatus.success) {
          OverlayService.showToastNotification(
            title: context.l10n.passwordChanged,
            message: context.l10n.yourPasswordUpdatedSuccessfully,
            type: ToastificationType.success,
          );
          context.read<AuthCubit>().resetState();
          context.goNamed(AppRouterLinks.login.name);
        }
      },
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.resetPassword),
          ),
          body: SafeArea(
            top: false,
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: CustomLayoutPadding.defaultScreenLargePadding,
                    child: FormBuilder(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            spacing: 16,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Text(
                                      context.l10n.newPassword,
                                      style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                                    ),
                                  ),
                                  FormBuilderTextField(
                                    name: ConfirmNewPasswordFormKeys.password,
                                    textInputAction: TextInputAction.next,
                                    keyboardType: TextInputType.text,
                                    obscureText: obscureText,
                                    decoration: InputDecoration(
                                      hintText: context.l10n.enterPassword,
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
                                    validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(errorText: context.l10n.requiredField),
                                      FormBuilderValidators.minLength(
                                        GeneralConstants.minPasswordLength,
                                        errorText: context.l10n.passwordMustBeCharactersLong(GeneralConstants.minPasswordLength),
                                      ),
                                    ]),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Text(
                                      context.l10n.confirmNewPassword,
                                      style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                                    ),
                                  ),
                                  BlocSelector<AuthCubit, AuthState, bool>(
                                    selector: (state) => state.resetPasswordStatus == GeneralStatus.loading,
                                    builder: (context, isLoading) => FormBuilderTextField(
                                      name: ConfirmNewPasswordFormKeys.confirmPassword,
                                      textInputAction: TextInputAction.done,
                                      keyboardType: TextInputType.text,
                                      obscureText: obscureText,
                                      decoration: InputDecoration(
                                        hintText: context.l10n.confirmNewPassword,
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
                                      validator: (value) {
                                        final password = _formKey.currentState?.fields[ConfirmNewPasswordFormKeys.password]?.value;
                                        return validatePassword(value, confirmPassword: password);
                                      },
                                      onSubmitted: (value) {
                                        if (!isLoading && _formKey.currentState!.saveAndValidate()) {
                                          final formValue = _formKey.currentState!.value;
                                          context.read<AuthCubit>().setResetPasswordDto(
                                                password: formValue[ConfirmNewPasswordFormKeys.password],
                                                confirmPassword: formValue[ConfirmNewPasswordFormKeys.confirmPassword],
                                              );
                                          context.read<AuthCubit>().resetPassword();
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.passwordMustBeCharactersLongShouldInclude(GeneralConstants.minPasswordLength),
                                    style: passwordHintStyle,
                                  ),
                                  const SizedBox(height: 16),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(context.l10n.oneUppercaseLetter, style: passwordHintStyle),
                                      Text(context.l10n.oneLowercaseLetter, style: passwordHintStyle),
                                      Text(context.l10n.oneNumber, style: passwordHintStyle),
                                      Text(context.l10n.oneSpecialCharacter, style: passwordHintStyle),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                          BlocSelector<AuthCubit, AuthState, bool>(
                            selector: (state) => state.resetPasswordStatus == GeneralStatus.loading,
                            builder: (context, isLoading) => FilledButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      if (_formKey.currentState!.saveAndValidate()) {
                                        final formValue = _formKey.currentState!.value;
                                        context.read<AuthCubit>().setResetPasswordDto(
                                              password: formValue[ConfirmNewPasswordFormKeys.password],
                                              confirmPassword: formValue[ConfirmNewPasswordFormKeys.confirmPassword],
                                            );
                                        context.read<AuthCubit>().resetPassword();
                                      }
                                    },
                              child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.submit),
                            ),
                          )
                        ],
                      ),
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
