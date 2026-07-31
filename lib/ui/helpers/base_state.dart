import 'package:flutter/material.dart';

mixin SafeStateMixin<T extends StatefulWidget> on State<T> {
  void safeSetState(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  void ifMounted(VoidCallback fn) {
    if (mounted) fn();
  }
}