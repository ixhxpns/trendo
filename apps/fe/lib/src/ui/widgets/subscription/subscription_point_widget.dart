import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';

class SubscriptionPointWidget extends StatelessWidget {
  final String title;
  final String description;
  final bool showPlus;

  const SubscriptionPointWidget({
    super.key,
    required this.title,
    required this.description,
    required this.showPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 4, right: 16),
            child: showPlus
                ? Builder(
                    builder: (context) {
                      final color = Theme.of(context).iconTheme.color;
                      final ColorFilter? filter = color != null ? ColorFilter.mode(color, BlendMode.srcIn) : null;
                      return SvgPicture.asset(
                        AppIcons.checkmark,
                        colorFilter: filter,
                      );
                    },
                  )
                : SvgPicture.asset(AppIcons.plusOutlined),
          ),
          Expanded(
            child: Text.rich(
              softWrap: true,
              TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: title,
                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointHeader,
                  ),
                  TextSpan(
                    text: description,
                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointDescription,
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
