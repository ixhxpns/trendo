import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/bloc/auth/auth_state.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';

final class ResetPasswordEmailScreen extends StatefulWidget {
  const ResetPasswordEmailScreen({super.key});

  @override
  State<ResetPasswordEmailScreen> createState() => _ResetPasswordEmailScreenState();
}

class _ResetPasswordEmailScreenState extends State<ResetPasswordEmailScreen> {
  final _formFieldKey = GlobalKey<FormBuilderFieldState>();

  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().setResetPasswordDto(clear: true);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) => previous.resetPasswordEmailStatus != current.resetPasswordEmailStatus,
      listener: (context, state) {
        if (state.resetPasswordEmailStatus == GeneralStatus.success) {
          OverlayService.showToastNotification(
            title: context.l10n.weHaveSentCode,
            message: context.l10n.pleaseCheckEmail(_formFieldKey.currentState!.value),
            type: ToastificationType.success,
          );
          context.pushNamed(AppRouterLinks.resetPasswordCode.name);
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
            child: Padding(
              padding: CustomLayoutPadding.defaultScreenLargePadding,
              child: BlocSelector<AuthCubit, AuthState, bool>(
                selector: (state) => state.resetPasswordEmailStatus == GeneralStatus.loading,
                builder: (context, isLoading) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          key: _formFieldKey,
                          name: 'email',
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.emailAddress,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          decoration: InputDecoration(hintText: context.l10n.enterYourEmail),
                          validator: FormBuilderValidators.compose([
                            FormBuilderValidators.required(errorText: context.l10n.requiredField),
                            FormBuilderValidators.email(errorText: context.l10n.wrongEmailFormat),
                          ]),
                          onSubmitted: (value) {
                            if (!isLoading && _formFieldKey.currentState!.validate()) {
                              context.read<AuthCubit>().forgotPassword(_formFieldKey.currentState!.value);
                            }
                          },
                        ),
                      ],
                    ),
                    FilledButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              if (_formFieldKey.currentState!.validate()) {
                                context.read<AuthCubit>().forgotPassword(_formFieldKey.currentState!.value);
                              }
                            },
                      child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.sendCodeToEmail),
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
