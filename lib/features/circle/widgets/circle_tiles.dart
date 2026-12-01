import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors, BrandColors;
import '../../../app/app_strings.dart' show AppStrings;

/// Blue "Sync contacts · Sync →" tile.
class SyncContactsTile extends StatelessWidget {
  const SyncContactsTile({
    super.key,
    required this.isLoading,
    required this.onSync,
    this.needsSettings = false,
  });

  final bool isLoading;
  final VoidCallback onSync;
  final bool needsSettings; // permission off for good -> "Open settings"

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryTint,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: isLoading ? null : onSync,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.contact_page_outlined,
                  size: 20,
                  color: AppColors.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: _TitleBody(
                  title: AppStrings.syncContacts,
                  body: AppStrings.syncContactsBody,
                ),
              ),
              const SizedBox(width: 8),
              if (isLoading)
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Row(
                  children: [
                    Text(
                      needsSettings ? AppStrings.openSettings : AppStrings.sync,
                      style: const TextStyle(
                        color: AppColors.textLink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: AppColors.primaryColor,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White "Invite with a link" tile with a WhatsApp-green icon.
class InviteLinkTile extends StatelessWidget {
  const InviteLinkTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.borderColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: BrandColors.whatsApp,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chat_bubble_rounded,
                  size: 12,
                  color: AppColors.onColor,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: _TitleBody(
                  title: AppStrings.inviteWithLink,
                  body: AppStrings.inviteWithLinkBody,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TitleBody extends StatelessWidget {
  const _TitleBody({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textHeading,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          body,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
        ),
      ],
    );
  }
}
