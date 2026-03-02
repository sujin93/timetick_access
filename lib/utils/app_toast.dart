import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/app_color.dart';

enum ToastPosition { top, center, bottom }

class AppToast {
  static void show({
    required String message,
    ToastPosition position = ToastPosition.bottom,
    Color backgroundColor = Colors.black,
    Color textColor = Colors.white,
    int durationSeconds = 2,
  }) {
    Alignment alignment;
    double marginTop = 0;
    double marginBottom = 0;

    switch (position) {
      case ToastPosition.top:
        alignment = Alignment.topCenter;
        marginTop = 60;
        break;
      case ToastPosition.center:
        alignment = Alignment.center;
        break;
      case ToastPosition.bottom:
      default:
        alignment = Alignment.bottomCenter;
        marginBottom = 60;
    }

    Get.showSnackbar(
      GetSnackBar(
        messageText: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: textColor, fontSize: 14),
        ),
        backgroundColor: backgroundColor,
        duration: Duration(seconds: durationSeconds),
        snackPosition: SnackPosition.BOTTOM,
        margin: EdgeInsets.only(
          top: marginTop,
          bottom: marginBottom,
          left: 20,
          right: 20,
        ),
        borderRadius: 10,
        animationDuration: const Duration(milliseconds: 300),
        isDismissible: true,
        forwardAnimationCurve: Curves.easeOut,
        reverseAnimationCurve: Curves.easeIn,
      ),
    );
  }

  /// Predefined styles

  static void success(
    String message, {
    ToastPosition position = ToastPosition.bottom,
  }) {
    show(message: message, position: position, backgroundColor: Colors.green);
  }

  static void error(
    String message, {
    ToastPosition position = ToastPosition.bottom,
  }) {
    show(message: message, position: position, backgroundColor: Colors.red);
  }

  static void warning(
    String message, {
    ToastPosition position = ToastPosition.bottom,
  }) {
    show(message: message, position: position, backgroundColor: Colors.orange);
  }

  static void info(
    String message, {
    ToastPosition position = ToastPosition.bottom,
  }) {
    show(
      message: message,
      position: position,
      backgroundColor: AppColor.idealColor,
    );
  }
}
