import 'package:flutter/material.dart';

class AppLoading {
  OverlayEntry? _entry;

  void show(BuildContext context) {
    _entry = OverlayEntry(
      builder: (_) => const ColoredBox(
        color: Color(0x55000000),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
    Overlay.of(context).insert(_entry!);
  }

  void hide() {
    _entry?.remove();
    _entry = null;
  }
}