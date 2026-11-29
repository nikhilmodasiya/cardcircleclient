import 'package:flutter/material.dart' show Color;

/// Small helpers for reading API JSON safely.
class JsonUtils {
  static int toInt(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

  static double toDouble(Object? v) =>
      v is num ? v.toDouble() : double.tryParse('$v') ?? 0;

  static String? toStr(Object? v) {
    final s = v?.toString();
    return (s == null || s.isEmpty) ? null : s;
  }

  /// "#1F4FE0" / "1F4FE0" / "#801F4FE0" -> Color. [fallback] when invalid.
  static Color toColor(Object? v, Color fallback) {
    final hex = '$v'.replaceFirst('#', '');
    final value = int.tryParse(hex.length == 6 ? 'FF$hex' : hex, radix: 16);
    return value == null ? fallback : Color(value);
  }

  /// Color -> "#AARRGGBB" (for toJson).
  static String fromColor(Color c) =>
      '#${c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';
}
