import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_cubit.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_state.dart';
import 'package:trendo/src/domain/models/dtos/inspiration_dto.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';

class InspirationOverviewImage extends StatelessWidget {
  final InspirationDto inspirationItem;

  const InspirationOverviewImage({
    super.key,
    required this.inspirationItem,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          child: GestureDetector(
            onTap: () {
              context.read<InspirationCubit>().setCurrentInspiration(inspirationItem);
              context.goNamed(AppRouterLinks.inspirationDetails.name);
            },
            child: CachedNetworkImage(
              imageUrl: inspirationItem.image,
              placeholder: (context, url) => Container(
                color: AppColors.gray,
                height: 240,
                child: ProgressLoaderWidget(),
              ),
              errorWidget: (context, url, error) => Icon(Icons.error),
              placeholderFadeInDuration: Duration(milliseconds: 100),
              fadeInDuration: Duration(milliseconds: 200),
              fadeInCurve: Curves.easeInBack,
            ),
          ),
        ),
        Positioned(
          right: 12,
          top: 12,
          child: BlocSelector<InspirationCubit, InspirationState, bool>(
            selector: (state) => state.savingImageStatus == GeneralStatus.loading || state.deletingImageStatus == GeneralStatus.loading,
            builder: (context, isLoading) => GestureDetector(
              onTap: isLoading
                  ? null
                  : () {
                      if (inspirationItem.id != null) {
                        context.read<InspirationCubit>().deleteInspiration(inspirationItem);
                      } else {
                        context.read<InspirationCubit>().saveInspiration(inspirationItem.image);
                      }
                    },
              child: inspirationItem.id != null ? SvgPicture.asset(AppIcons.heartFilled) : SvgPicture.asset(AppIcons.heartEmpty),
            ),
          ),
        )
      ],
    );
  }
}
