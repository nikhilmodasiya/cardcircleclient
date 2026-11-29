import 'package:flutter/material.dart';

import '../app/app_colors.dart' show AppColors;

/// White rounded box with thin dividers between rows
/// ("Your cards", contact lists, popular stores).
class ListGroup extends StatelessWidget {
  const ListGroup({super.key, required this.children, this.radius = 22});

  final List<Widget> children;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.colorWhite,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: const BorderSide(color: AppColors.borderColor),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.dividerColor,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Small grey label above a group, with an optional blue text on the right.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textHint,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: const TextStyle(
                color: AppColors.primaryColor,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

/// Back button on the left, small grey label on the right ("Set up · cards").
class SetupHeader extends StatelessWidget {
  const SetupHeader({super.key, required this.label, required this.onBack});

  final String label;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: AppColors.colorWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.borderColor),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onBack,
            child: const SizedBox.square(
              dimension: 44,
              child: Icon(
                Icons.arrow_back,
                size: 22,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        const Spacer(),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textHint,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Big page title + grey subtitle used on the setup screens.
class SetupTitle extends StatelessWidget {
  const SetupTitle({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 32,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: AppColors.colorBlack,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
