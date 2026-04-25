import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:trendo/src/constants/external_links.dart';
import 'package:trendo/src/domain/services/url_launcher_service.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/text_theme.dart';

final class PrivacyPolicyWidget extends StatelessWidget {
  const PrivacyPolicyWidget({
    super.key,
    this.textColor,
    this.linkStyle,
    this.textAlign = TextAlign.start,
  });

  final Color? textColor;
  final TextStyle? linkStyle;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final TextStyle textStyle =
        textColor != null ? CustomTextTheme.privacyPolicyTextStyle.copyWith(color: textColor) : Theme.of(context).extension<CustomTextThemeExtension>()!.privacyPolicyTextStyle;
    final TextStyle linkTextStyle = linkStyle != null
        ? CustomTextTheme.privacyPolicyTextStyle.merge(linkStyle)
        : Theme.of(context).extension<CustomTextThemeExtension>()!.privacyPolicyTextStyle.copyWith(color: AppColors.blue);
    final TextAlign align = textAlign;
    return RichText(
      softWrap: true,
      textAlign: align,
      text: TextSpan(
        style: textStyle,
        children: [
          const TextSpan(text: 'By continuing, you agree to our '),
          TextSpan(
            text: 'Terms of Service',
            style: linkTextStyle,
            recognizer: TapGestureRecognizer()..onTap = () => UrlLauncherService.openUrlInExternalApp(ExternalLinks.termsOfServices),
          ),
          const TextSpan(text: ' and '),
          TextSpan(
            text: 'Privacy Policy.',
            style: linkTextStyle,
            recognizer: TapGestureRecognizer()..onTap = () => UrlLauncherService.openUrlInExternalApp(ExternalLinks.privacyPolicy),
          ),
        ],
      ),
    );
  }
}
