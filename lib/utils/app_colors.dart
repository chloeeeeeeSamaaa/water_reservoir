import 'package:flutter/material.dart';
import 'app_theme.dart';

class StatusColors {
  static Color background(String status) {
    return status == 'SAFE' ? AppTheme.safeBg : AppTheme.unsafeBg;
  }

  static Color foreground(String status) {
    return status == 'SAFE' ? AppTheme.safe : AppTheme.unsafe;
  }

  static Color light(String status) {
    return status == 'SAFE' ? AppTheme.safeLight : AppTheme.unsafeLight;
  }

  static IconData icon(String status) {
    return status == 'SAFE'
        ? Icons.check_circle_rounded
        : Icons.warning_rounded;
  }
}