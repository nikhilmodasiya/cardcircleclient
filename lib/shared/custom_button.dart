import 'package:flutter/material.dart';

import '../app/app_colors.dart' show AppColors;

class CustomButton extends StatelessWidget {
  final Function() action;

  final String? text;

  final bool showLoader;
  final bool isEnabled;

  final Color btnColor;
  final Color disabledColor;
  final Color loaderColor;

  final TextStyle? txtStyle;
  final double offsetDy;
  final bool? hideShadow;
  final EdgeInsets? cMargin;
  final double height;
  final Gradient? gradient;
  final BorderSide? border;
  final IconData? icon;
  final IconData? trailingIcon;

  const CustomButton({
    super.key,
    this.text,
    required this.action,
    this.showLoader = false,
    this.txtStyle,
    this.btnColor = AppColors.primaryColor,
    this.disabledColor = AppColors.colorBlack,
    this.loaderColor = AppColors.colorWhite,
    this.offsetDy = 3,
    this.cMargin,
    this.hideShadow = false,
    this.height = 45.0,
    this.isEnabled = true,
    this.gradient,
    this.border,
    this.icon,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: cMargin ?? const EdgeInsets.all(12.0),
      padding: const EdgeInsets.symmetric(vertical: 1.0),
      decoration: BoxDecoration(
        gradient: isEnabled ? gradient : null,
        border: border == null ? null : Border.fromBorderSide(border!),
        color: isEnabled ? btnColor : disabledColor,
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Material(
        color: isEnabled && gradient != null
            ? AppColors.colorTransparent
            : isEnabled
            ? btnColor
            : disabledColor,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          splashColor: AppColors.colorWhite.withAlpha(40),
          highlightColor: AppColors.colorWhite.withAlpha(10),
          borderRadius: BorderRadius.circular(10),
          onTap: isEnabled && !showLoader ? action : null,
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Center(
              child: showLoader
                  ? CircularProgressIndicator(color: loaderColor)
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon != null) ...[
                          Icon(
                            icon,
                            size: 18,
                            color: txtStyle?.color ?? AppColors.colorWhite,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            text!,
                            textAlign: TextAlign.center,
                            style:
                                txtStyle ??
                                const TextStyle(
                                  fontFamily: 'Canela',
                                  letterSpacing: 1.5,
                                  color: AppColors.colorWhite,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                        if (trailingIcon != null) ...[
                          const SizedBox(width: 8),
                          Icon(
                            trailingIcon,
                            size: 18,
                            color: txtStyle?.color ?? AppColors.colorWhite,
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
