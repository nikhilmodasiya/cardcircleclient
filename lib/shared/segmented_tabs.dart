import 'package:flutter/material.dart';

import '../app/app_colors.dart' show AppColors;

/// Grey pill with two or more tabs; the picked one is a white chip
/// ("Following · 173 | Followers · 248", "Friends | Cards").
class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelect,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (final v in values)
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  color: v == selected
                      ? AppColors.surface
                      : AppColors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: v == selected
                      ? [
                          BoxShadow(
                            color: AppColors.shadow.withAlpha(18),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onSelect(v),
                  child: SizedBox(
                    height: 40,
                    child: Center(
                      child: Text(
                        labelOf(v),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: v == selected
                              ? AppColors.textHeading
                              : AppColors.textHint,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
