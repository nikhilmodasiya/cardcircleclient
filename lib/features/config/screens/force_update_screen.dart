import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/custom_button.dart' show CustomButton;
import '../provider/config_provider.dart';

/// Shown when GET /config says is_force_update = true and this install is
/// older than the store version. The user can't go back or skip it.
class ForceUpdateScreen extends ConsumerWidget {
  const ForceUpdateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final latest = config.config?.latestVersion.split('+').first;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Icon(
                  Icons.system_update_rounded,
                  size: 72,
                  color: AppColors.primaryColor,
                ),
                const SizedBox(height: 24),
                const Text(
                  AppStrings.updateRequired,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  latest == null || latest.isEmpty
                      ? AppStrings.updateRequiredMessage
                      : '${AppStrings.updateRequiredMessage}\n(v$latest)',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 15,
                    height: 1.47,
                  ),
                ),
                const Spacer(),
                CustomButton(
                  cMargin: EdgeInsets.zero,
                  text: AppStrings.updateNow,
                  action: ref.read(configProvider.notifier).openStore,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
