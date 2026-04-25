import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/subscriptions/subscriptions_cubit.dart';
import 'package:trendo/src/bloc/subscriptions/subscriptions_state.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';

class SubscriptionCancelingReasonScreen extends StatefulWidget {
  const SubscriptionCancelingReasonScreen({super.key});

  @override
  State<SubscriptionCancelingReasonScreen> createState() => _SubscriptionCancelingReasonScreenState();
}

class _SubscriptionCancelingReasonScreenState extends State<SubscriptionCancelingReasonScreen> {
  final _formFieldKey = GlobalKey<FormBuilderFieldState>();

  @override
  Widget build(BuildContext context) {
    final int? selectedReason = context.watch<SubscriptionsCubit>().state.reason;
    final bool showOtherText = selectedReason == 7;

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            context.l10n.shareReason,
            style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionScreenHeader,
          ),
          _CommonRadio(
            title: context.l10n.dontUseAppEnough,
            value: 1,
            groupValue: selectedReason,
            onChanged: (value) {
              if (value != null) {
                context.read<SubscriptionsCubit>().setReason(value);
              }
            },
          ),
          _CommonRadio(
            title: context.l10n.freeVersionEnough,
            value: 2,
            groupValue: selectedReason,
            onChanged: (value) {
              if (value != null) {
                context.read<SubscriptionsCubit>().setReason(value);
              }
            },
          ),
          _CommonRadio(
            title: context.l10n.recommendationsDontMatch,
            value: 3,
            groupValue: selectedReason,
            onChanged: (value) {
              if (value != null) {
                context.read<SubscriptionsCubit>().setReason(value);
              }
            },
          ),
          _CommonRadio(
            title: context.l10n.priceTooHigh,
            value: 4,
            groupValue: selectedReason,
            onChanged: (value) {
              if (value != null) {
                context.read<SubscriptionsCubit>().setReason(value);
              }
            },
          ),
          _CommonRadio(
            title: context.l10n.experiencingTechnicalIssues,
            value: 5,
            groupValue: selectedReason,
            onChanged: (value) {
              if (value != null) {
                context.read<SubscriptionsCubit>().setReason(value);
              }
            },
          ),
          _CommonRadio(
            title: context.l10n.foundAnotherApp,
            value: 6,
            groupValue: selectedReason,
            onChanged: (value) {
              if (value != null) {
                context.read<SubscriptionsCubit>().setReason(value);
              }
            },
          ),
          _CommonRadio(
            title: context.l10n.other,
            value: 7,
            groupValue: selectedReason,
            onChanged: (value) {
              if (value != null) {
                context.read<SubscriptionsCubit>().setReason(value);
              }
            },
          ),
          if (showOtherText)
            FormBuilderTextField(
              key: _formFieldKey,
              name: 'reason',
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.text,
              autovalidateMode: AutovalidateMode.onUnfocus,
              decoration: InputDecoration(hintText: context.l10n.pleaseSpecify),
              validator: FormBuilderValidators.compose([]),
              onSubmitted: (value) {},
            ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.violet),
              onPressed: () {
                context.pop();
              },
              child: Text(context.l10n.stayTrendoPro),
            ),
          ),
          BlocBuilder<SubscriptionsCubit, SubscriptionsState>(
            buildWhen: (previous, current) => previous.reason != current.reason,
            builder: (context, state) {
              return TextButton(
                onPressed: () {
                  if (state.reason != null) {
                    context.goNamed(AppRouterLinks.subscriptionsCanceling.name);
                  }
                },
                child: Text(
                  context.l10n.cancelProPlan,
                  style: TextStyle(color: state.reason != null ? AppColors.red : AppColors.silver),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CommonRadio extends StatelessWidget {
  final int value;
  final int? groupValue;
  final String title;
  final ValueChanged<int?> onChanged;

  const _CommonRadio({required this.value, required this.groupValue, required this.onChanged, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: InkWell(
        highlightColor: AppColors.seaSalt,
        splashColor: AppColors.seaSalt,
        onTap: () => onChanged(value),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Radio<int>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
              activeColor: AppColors.night,
              fillColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected) ? AppColors.night : AppColors.flashWhite,
              ),
              visualDensity: const VisualDensity(
                horizontal: VisualDensity.minimumDensity,
                vertical: VisualDensity.minimumDensity,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).extension<CustomTextThemeExtension>()?.cancelReason,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
