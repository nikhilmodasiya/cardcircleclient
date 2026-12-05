import 'package:flutter/material.dart';

import '../app/app_colors.dart' show AppColors;
import 'list_group.dart' show ListGroup;

/// One row of [showActionSheet].
class SheetAction<T> {
  const SheetAction({
    required this.value,
    required this.label,
    required this.icon,
    this.subtitle,
    this.isDestructive = false,
  });

  final T value;
  final String label;
  final IconData icon;
  final String? subtitle; // one short line on what it does
  final bool isDestructive; // red, in its own group ("Block", "Remove")
}

/// Bottom sheet: a header ([leading] avatar, [title], [subtitle]), then the
/// actions in a white group, destructive ones in a second group below.
/// Returns the tapped action's value, or null when dismissed.
Future<T?> showActionSheet<T>(
  BuildContext context, {
  required String title,
  required List<SheetAction<T>> actions,
  String? subtitle,
  Widget? leading,
}) {
  final normal = actions.where((a) => !a.isDestructive).toList();
  final destructive = actions.where((a) => a.isDestructive).toList();
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) {
      Widget group(List<SheetAction<T>> list) => ListGroup(
        radius: 18,
        children: [
          for (final a in list)
            _ActionRow(
              action: a,
              onTap: () => Navigator.of(context).pop(a.value),
            ),
        ],
      );
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(title: title, subtitle: subtitle, leading: leading),
              const SizedBox(height: 18),
              if (normal.isNotEmpty) group(normal),
              if (normal.isNotEmpty && destructive.isNotEmpty)
                const SizedBox(height: 12),
              if (destructive.isNotEmpty) group(destructive),
            ],
          ),
        ),
      );
    },
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.title, this.subtitle, this.leading});

  final String title;
  final String? subtitle;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 14)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textHeading,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Tinted icon tile, label (+ subtitle), chevron.
class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.action, required this.onTap});

  final SheetAction<dynamic> action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final red = action.isDestructive;
    final fg = red ? AppColors.destructiveText : AppColors.primaryColor;
    final bg = red ? AppColors.destructiveTint : AppColors.primaryTint;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(action.icon, size: 20, color: fg),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    action.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: red
                          ? AppColors.destructiveText
                          : AppColors.textHeading,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (action.subtitle != null)
                    Text(
                      action.subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textHint,
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textHint,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
