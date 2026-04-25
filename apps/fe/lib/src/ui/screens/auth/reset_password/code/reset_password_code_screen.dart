import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/auth/auth_cubit.dart';
import 'package:trendo/src/bloc/auth/auth_state.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';

final class ResetPasswordCodeScreen extends StatefulWidget {
  const ResetPasswordCodeScreen({super.key});

  @override
  State<ResetPasswordCodeScreen> createState() => _ResetPasswordCodeScreenState();
}

class _ResetPasswordCodeScreenState extends State<ResetPasswordCodeScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) => previous.resetPasswordCodeStatus != current.resetPasswordCodeStatus,
      listener: (context, state) {
        if (state.resetPasswordCodeStatus == GeneralStatus.success) {
          context.pushNamed(AppRouterLinks.resetPasswordNewPassword.name);
        }
      },
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.resetPassword),
          ),
          body: Padding(
            padding: CustomLayoutPadding.defaultScreenLargePadding,
            child: FormBuilder(
              key: _formKey,
              child: BlocBuilder<AuthCubit, AuthState>(
                buildWhen: (previous, current) =>
                    previous.resetPasswordDto != current.resetPasswordDto || previous.resetPasswordCodeStatus != current.resetPasswordCodeStatus,
                builder: (context, state) => Column(
                  children: [
                    Text(
                      context.l10n.weHaveSentVerificationCodeEmail(state.resetPasswordDto?.email ?? ''),
                        style: Theme.of(context).extension<CustomTextThemeExtension>()?.toastMessageStyle,
                      // style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.onyx),
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            context.l10n.code,
                            style: Theme.of(context).extension<CustomTextThemeExtension>()?.mainInputLabelStyle,
                          ),
                        ),
                        Row(
                          spacing: 8,
                          children: List.generate(6, (int index) {
                            return Flexible(
                              flex: 1,
                              child: FormBuilderTextField(
                                name: 'code${index + 1}',
                                textInputAction: TextInputAction.next,
                                keyboardType: TextInputType.number,
                                validator: FormBuilderValidators.required(errorText: context.l10n.codeIsntCorrect),
                                textAlign: TextAlign.center,
                                maxLength: 1,
                                decoration: const InputDecoration(counterText: ''),
                                onChanged: (value) {
                                  if (value != null && value.length == 1) {
                                    if (index < 5) {
                                      FocusScope.of(context).nextFocus();
                                    } else {
                                      if (_formKey.currentState!.saveAndValidate()) {
                                        FocusScope.of(context).unfocus();
                                        final String code = _formKey.currentState!.value.values.join('');
                                        context.read<AuthCubit>().checkResetPasswordCode(code);
                                      }
                                    }
                                  } else if (value != null && value.isEmpty && index > 0) {
                                    FocusScope.of(context).previousFocus();
                                  }
                                },
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 6),
                        state.resetPasswordCodeStatus == GeneralStatus.error

                            ? Text(
                                context.l10n.codeIsntCorrect,
                                 style: Theme.of(context).extension<CustomTextThemeExtension>()?.errorTextStyle,
                              )
                            : const SizedBox.shrink(),
                      ],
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
