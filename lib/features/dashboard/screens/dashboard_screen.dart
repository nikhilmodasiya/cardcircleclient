import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart' show SvgPicture;

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../auth/provider/auth_provider.dart';
import '../../auth/provider/profile_photo_provider.dart';
import '../provider/dashboard_provider.dart';
import '../widgets/dashboard_app_bar.dart';
import '../widgets/dashboard_bottom_bar.dart';

/// Dashboard shell: header + floating bottom tab bar (Figma "06 · Home").
/// Tab contents are placeholders for now.
/// No variables here: values come from dashboardProvider / authProvider.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final dashboardNotifier = ref.read(dashboardProvider.notifier);
    final user = ref.watch(authProvider.select((s) => s.user));
    final photo = ref.watch(profilePhotoProvider);

    return Scaffold(
      extendBody: true, // content scrolls behind the floating tab bar
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            DashboardAppBar(
              title: dashboard.tab.label,
              initials: _initials(user?.name),
              photoUrl: user?.photoUrl,
              localPhotoPath: photo.localPath,
              isPhotoLoading: photo.isLoading,
              unreadNotifications: dashboard.unreadNotifications,
              onBellTap: () {}, // notifications screen comes later
              onAvatarTap: () => _showAccountSheet(context, ref),
            ),
            Expanded(
              // IndexedStack keeps each tab's scroll position.
              child: IndexedStack(
                index: dashboard.tab.index,
                children: [
                  for (final tab in DashboardTab.values) _TabPlaceholder(tab),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DashboardBottomBar(
        selected: dashboard.tab,
        onSelected: dashboardNotifier.selectTab,
      ),
    );
  }

  /// "Aarav Mehta" -> "AM"
  String _initials(String? name) {
    final parts = (name ?? '').trim().split(RegExp(r'\s+'));
    final letters = parts.where((p) => p.isNotEmpty).take(2).map((p) => p[0]);
    return letters.isEmpty ? '?' : letters.join().toUpperCase();
  }

  /// Avatar tap -> Log out / Delete account.
  void _showAccountSheet(BuildContext context, WidgetRef ref) {
    final authNotifier = ref.read(authProvider.notifier);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(AppStrings.changeProfilePhoto),
              onTap: () {
                Navigator.pop(sheetContext);
                ref.read(profilePhotoProvider.notifier).pickFromGallery();
              },
            ),
            if (ref.read(authProvider).user?.photoUrl != null)
              ListTile(
                leading: const Icon(Icons.hide_image_outlined),
                title: const Text(AppStrings.removePhoto),
                onTap: () {
                  Navigator.pop(sheetContext);
                  ref.read(profilePhotoProvider.notifier).removePhoto();
                },
              ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text(AppStrings.logout),
              onTap: () {
                Navigator.pop(sheetContext);
                authNotifier.logout();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: AppColors.colorRed,
              ),
              title: const Text(
                AppStrings.deleteAccount,
                style: TextStyle(color: AppColors.colorRed),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _confirmDelete(context, authNotifier);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AuthNotifier authNotifier,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.deleteAccountTitle),
        content: const Text(AppStrings.deleteAccountBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              AppStrings.delete,
              style: TextStyle(color: AppColors.colorRed),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) authNotifier.deleteAccount();
  }
}

/// Replace with the real tab screens later.
class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder(this.tab);
  final DashboardTab tab;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(tab.iconPath, width: 40, height: 40),
          const SizedBox(height: 8),
          Text(
            '${tab.label} — ${AppStrings.comingSoon}',
            style: const TextStyle(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}
