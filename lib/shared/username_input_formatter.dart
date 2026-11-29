import 'package:flutter/services.dart';

/// Username rule: lowercase letters, numbers, "." and "_" (a-z, 0-9, . _).
/// - Capital letters are turned into lowercase ("Aniket" -> "aniket").
/// - Anything else is removed: spaces, "@", "-", emoji...
/// Works for typing AND pasting, and keeps the cursor in the right place.
class UsernameInputFormatter extends TextInputFormatter {
  /// Everything except a-z, 0-9, "." and "_".
  /// A getter (not `static final`) so hot reload picks up rule changes.
  static RegExp get _notAllowed => RegExp(r'[^a-z0-9._]');

  static String clean(String value) =>
      value.toLowerCase().replaceAll(_notAllowed, '');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = clean(newValue.text);
    if (text == newValue.text) return newValue;

    // Cursor = number of allowed characters before the old cursor.
    final cursor = newValue.selection.end.clamp(0, newValue.text.length);
    final offset = clean(newValue.text.substring(0, cursor)).length;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
