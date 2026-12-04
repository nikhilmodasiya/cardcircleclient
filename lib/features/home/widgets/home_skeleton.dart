import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../shared/shimmer.dart';

/// Home's first load: welcome card + two step cards as shimmer blocks.
/// Shown only until the first data arrives; later refreshes keep the real
/// content on screen.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppDimens.screenPadding,
          8,
          AppDimens.screenPadding,
          0,
        ),
        children: const [
          ShimmerBox(height: 280, radius: 24),
          SizedBox(height: 10),
          _StepSkeleton(),
          SizedBox(height: 10),
          _StepSkeleton(),
        ],
      ),
    );
  }
}

class _StepSkeleton extends StatelessWidget {
  const _StepSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: const Row(
        children: [
          ShimmerBox(width: 92, height: 72, radius: 14),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 52, height: 12, radius: 6),
                SizedBox(height: 10),
                ShimmerBox(width: 160, height: 18, radius: 8),
                SizedBox(height: 10),
                ShimmerBox(height: 12, radius: 6),
                SizedBox(height: 6),
                ShimmerBox(width: 120, height: 12, radius: 6),
              ],
            ),
          ),
          SizedBox(width: 12),
          ShimmerBox(height: 44, circle: true),
        ],
      ),
    );
  }
}
