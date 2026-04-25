import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_cubit.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_state.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/ui/widgets/ai_stylist/outfit_check/ai_stylist_outfit_check_feedback_widget.dart';
import 'package:trendo/src/ui/widgets/inspiration/inspiration_overview_image.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';

final class InspirationDetailsScreen extends StatelessWidget {
  const InspirationDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<InspirationCubit>().inspirationCheck();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.forYou),
      ),
      body: BlocBuilder<InspirationCubit, InspirationState>(
        buildWhen: (previous, current) => previous.currentInspiration != current.currentInspiration,
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              InspirationOverviewImage(inspirationItem: state.currentInspiration!),
              const SizedBox(height: 16),
              BlocBuilder<InspirationCubit, InspirationState>(
                buildWhen: (previous, current) => previous.outfitAiCheckStatus != current.outfitAiCheckStatus,
                builder: (context, state) {
                  if (state.outfitAiCheckStatus == GeneralStatus.loading) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: ProgressLoaderWidget(),
                    );
                  } else {
                    return AiStylistOutfitCheckFeedbackWidget(outfitCheck: state.outfitAiCheck!);
                  }
                },
              )
            ],
          );
        },
      ),
    );
  }
}
