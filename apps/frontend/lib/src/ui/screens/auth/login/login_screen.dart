import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/bloc/auth/auth_state.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/constants/general_constants.dart';
import 'package:trendo/src/enums/auth_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/privacy_policy/privacy_policy_widget.dart';

final class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  bool obscureText = true;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.loginStatus == AuthStatus.authenticated) {
          FocusManager.instance.primaryFocus?.unfocus();
          context.read<ProfileCubit>().getCurrentProfile();
          context.goNamed(AppRouterLinks.inspiration.name);
        }
      },
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.logIn),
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 6,
                                children: [
                                  Text(
                                    context.l10n.email,
                                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                                  ),
                                  FormBuilderTextField(
                                    name: SignInFormKeys.email,
                                    textInputAction: TextInputAction.next,
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: InputDecoration(hintText: context.l10n.enterYourEmail),
                                    validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(errorText: context.l10n.requiredField),
                                      FormBuilderValidators.email(errorText: context.l10n.wrongEmailFormat),
                                    ]),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 6,
                                children: [
                                  Text(
                                    context.l10n.password,
                                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                                  ),
                                  BlocSelector<AuthCubit, AuthState, bool>(
                                    selector: (state) => state.loginStatus == AuthStatus.loading,
                                    builder: (context, isLoading) => FormBuilderTextField(
                                      name: SignInFormKeys.password,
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
                                      obscureText: obscureText,
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(errorText: context.l10n.requiredField),
                                        FormBuilderValidators.minLength(
                                          GeneralConstants.minPasswordLength,
                                          errorText: context.l10n.passwordMustBeCharactersLong(GeneralConstants.minPasswordLength),
                                        ),
                                      ]),
                                      onSubmitted: isLoading ? null : (_) => context.read<AuthCubit>().login(_formKey),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              BlocSelector<AuthCubit, AuthState, bool>(
                                selector: (state) => state.loginStatus == AuthStatus.loading,
                                builder: (context, isLoading) => TextButton(
                                  onPressed: isLoading ? null : () => context.pushNamed(AppRouterLinks.resetPassword.name),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.blue,
                                  ),
                                  child: Text(context.l10n.forgotPassword),
                                ),
                              ),
                            ],
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: 10),
                              PrivacyPolicyWidget(),
                              const SizedBox(height: 16),
                              BlocSelector<AuthCubit, AuthState, bool>(
                                selector: (state) => state.loginStatus == AuthStatus.loading,
                                builder: (context, isLoading) => FilledButton(
                                  onPressed: () => isLoading ? null : context.read<AuthCubit>().login(_formKey),
                                  child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.logIn),
                                ),
                              ),
                            ],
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
