import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart' show SvgPicture;

import '../../../app/app_colors.dart' show AppColors;
import '../provider/dashboard_provider.dart';

/// Figma "06 · Home" tab bar:
/// - floating pill (358 x 62), 16px from the sides, frosted glass (blur)
/// - selected tab = solid blue pill (52px tall) with white icon + label
/// - other tabs = grey icon + label
class DashboardBottomBar extends StatelessWidget {
  const DashboardBottomBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final DashboardTab selected;
  final ValueChanged<DashboardTab> onSelected;

  static const double _height = 62;
  static const double _padding = 5; // 62 - 52 (pill) = 10 -> 5 each side

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final radius = BorderRadius.circular(_height / 2); // fully round

    return Padding(
      // Bar ends 24px above the screen bottom on iPhone (over the home bar).
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset > 0 ? 24 : 16),
      child: DecoratedBox(
        // Soft shadow under the glass.
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow.withAlpha(20),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            // Frosted glass: content scrolling behind the bar is blurred.
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              height: _height,
              padding: const EdgeInsets.all(_padding),
              decoration: BoxDecoration(
                color: AppColors.surface.withAlpha(200),
                borderRadius: radius,
                border: Border.all(color: AppColors.surface.withAlpha(230)),
              ),
              child: Row(
                children: [
                  for (final tab in DashboardTab.values)
                    Expanded(
                      child: _TabItem(
                        tab: tab,
                        isSelected: tab == selected,
                        onTap: () => onSelected(tab),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  final DashboardTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.tabActiveText : AppColors.tabInactive;
    return Semantics(
      button: true,
      selected: isSelected,
      label: tab.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.tabActive : AppColors.transparent,
            borderRadius: BorderRadius.circular(26), // fully round 52px pill
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                tab.iconPath,
                width: 15,
                height: 15,
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              ),
              const SizedBox(height: 4),
              Text(
                tab.label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  height: 1.1,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
