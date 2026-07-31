import 'package:flutter/material.dart';

enum AppToastStatus { success, error, warning, info }

class AppToast {
  static void show(BuildContext context, String message, AppToastStatus status) {
    final color = switch (status) {
      AppToastStatus.success => Colors.green,
      AppToastStatus.error => Colors.red,
      AppToastStatus.warning => Colors.orange,
      AppToastStatus.info => Colors.blue,
    };

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}