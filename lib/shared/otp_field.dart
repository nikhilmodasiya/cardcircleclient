import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_auth/smart_auth.dart';

import '../app/app_colors.dart' show AppColors;

/// One box per digit (design: "Verify your number").
/// A single invisible TextField sits on top of the boxes, so typing, paste
/// and SMS autofill all work normally:
/// - iOS: the code appears in the keyboard bar (AutofillHints.oneTimeCode).
/// - Android: SMS User Consent API asks once to read the incoming SMS,
///   then fills the code in. No app hash needed in the SMS text.
class OtpField extends StatefulWidget {
  const OtpField({
    super.key,
    required this.controller,
    required this.length,
    this.onChanged,
    this.enabled = true,
    this.obscureText = true,
  });

  final TextEditingController controller;
  final int length;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  /// Show a dot instead of the digit in each filled box.
  final bool obscureText;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    if (_isAndroid) _listenForSms();
  }

  @override
  void dispose() {
    if (_isAndroid) SmartAuth.instance.removeUserConsentApiListener();
    super.dispose();
  }

  /// Waits for the next OTP SMS. Keeps listening after each one so a
  /// resent code is picked up too; stops if the user denies the prompt.
  Future<void> _listenForSms() async {
    final result = await SmartAuth.instance.getSmsWithUserConsentApi(
      matcher: '\\d{${widget.length}}',
    );
    if (!mounted || result.isCanceled) return;

    final code = result.data?.code;
    if (code != null && code.length == widget.length && widget.enabled) {
      widget.controller.value = TextEditingValue(
        text: code,
        selection: TextSelection.collapsed(offset: code.length),
      );
      widget.onChanged?.call(code);
    }
    if (result.isSuccess) _listenForSms();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final length = widget.length;
    final enabled = widget.enabled;
    return SizedBox(
      height: 64,
      child: Stack(
        children: [
          // Boxes redraw whenever the controller text changes.
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, _) => Row(
              children: List.generate(length, (i) {
                final text = value.text;
                final isActive = enabled && i == text.length;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isActive
                            ? AppColors.primaryColor
                            : AppColors.borderColor,
                        width: isActive ? 1.5 : 1,
                      ),
                    ),
                    child: i >= text.length
                        ? null
                        : widget.obscureText
                        ? Text(
                            '*',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          )
                        : Text(
                            text[i],
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                  ),
                );
              }),
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: controller,
                enabled: enabled,
                autofocus: true,
                showCursor: false,
                enableInteractiveSelection: false,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(length),
                ],
                onChanged: widget.onChanged,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  counterText: '',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
