import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/app/app_cubit.dart';
import 'package:trendo/src/constants/custom_toastification_types.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/text_theme.dart';

final class OverlayService {
  const OverlayService._();

  static void showToastNotification({
    required String message,
    String? title,
    ToastificationType type = ToastificationType.warning,
    bool showProgressBar = false,
  }) {
    String icon = AppIcons.warningFilled;
    if (type == ToastificationType.error) {
      icon = AppIcons.closeFilled;
    } else if (type == ToastificationType.success) {
      icon = AppIcons.checkmarkFilled;
    } else if (type == CustomToastificationType.wardrobeAnalyzing) {
      icon = AppIcons.magicWand;
    }
    toastification.show(
      type: type,
      style: ToastificationStyle.flat,
      title: title != null ? Text(title, style: CustomTextTheme.toastTitleStyle) : null,
      description: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: showProgressBar ? 10 : 0,
        children: [
          Text(message, style: CustomTextTheme.toastMessageStyle),
          showProgressBar ? const LinearProgressIndicator(color: AppColors.blue) : const SizedBox(),
        ],
      ),
      alignment: Alignment.topCenter,
      autoCloseDuration: showProgressBar ? Duration(minutes: 30) : Duration(seconds: 5),
      closeOnClick: !showProgressBar,
      dragToClose: !showProgressBar,
      dismissDirection: DismissDirection.up,
      closeButton: ToastCloseButton(showType: showProgressBar ? CloseButtonShowType.none : CloseButtonShowType.always),
      boxShadow: lowModeShadow,
      icon: SvgPicture.asset(icon),
    );
  }

  static void dismissToastNotifications() {
    toastification.dismissAll(delayForAnimation: false);
  }

  static Future<T?> showBottomSheet<T>({
    required BuildContext context,
    required List<Widget> children,
    bool canDismiss = true,
  }) {
    final double maxHeight = MediaQuery.of(context).size.height * double.parse((3 / 4).toStringAsFixed(2));
    return showModalBottomSheet<T>(
      context: context,
      showDragHandle: false,
      isDismissible: canDismiss,
      enableDrag: canDismiss,
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: 600, maxHeight: maxHeight.roundToDouble()),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24))),
      clipBehavior: Clip.hardEdge,
      backgroundColor: context.read<AppCubit>().state.isDark ? AppColors.dark2500 : AppColors.white,
      builder: (BuildContext context) => Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 16),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.read<AppCubit>().state.isDark ? AppColors.dark2300 : AppColors.flashWhite,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const SizedBox(width: 50, height: 5),
                ),
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  static Future<bool?> showAlertDialog({
    required BuildContext context,
    String? message,
    String? title,
    String cancelButtonText = 'Cancel',
    String okButtonText = 'Ok',
  }) async {
    return await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: title != null
            ? Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.black,
                ),
              )
            : null,
        content: message != null
            ? Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.black,
                ),
              )
            : null,
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, false),
            textStyle: CustomTextTheme.dialogActionButtonTextStyle,
            child: Text(cancelButtonText),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, true),
            textStyle: CustomTextTheme.dialogActionButtonTextStyle.copyWith(fontWeight: FontWeight.w600),
            child: Text(okButtonText),
          ),
        ],
      ),
    );
  }
}
