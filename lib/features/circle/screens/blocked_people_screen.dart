import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/list_group.dart' show ListGroup;
import '../../../shared/page_header.dart' show PageHeader;
import '../provider/blocked_people_provider.dart';
import '../widgets/person_row.dart' show PersonAvatar, PillButton;

/// People the user blocked, each with "Unblock". Opened from Profile.
class BlockedPeopleScreen extends ConsumerWidget {
  const BlockedPeopleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(blockedPeopleProvider);
    final notifier = ref.read(blockedPeopleProvider.notifier);
    final list = state.list;

    final Widget body;
    if (!list.isLoaded) {
      body = const Center(child: CircularProgressIndicator());
    } else if (list.items.isEmpty) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
        children: const [
          Text(
            AppStrings.noBlockedPeople,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textHint, fontSize: 14),
          ),
        ],
      );
    } else {
      body = NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 300) notifier.loadMore();
          return false;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            0,
            AppDimens.screenPadding,
            32,
          ),
          children: [
            ListGroup(
              children: [
                for (final b in list.items)
                  Padding(
                    key: ValueKey(b.user.id),
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Row(
                      children: [
                        PersonAvatar(
                          initials: b.user.initials,
                          color: b.user.color,
                          photoUrl: b.user.photoUrl,
                          size: 42,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.user.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textHeading,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (b.user.username != null)
                                Text(
                                  '@${b.user.username}',
                                  style: const TextStyle(
                                    color: AppColors.textHint,
                                    fontSize: 13,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (state.busy.contains(b.user.id))
                          const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        else
                          PillButton(
                            label: AppStrings.unblock,
                            filled: false,
                            onTap: () => notifier.unblock(b.user.id),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
            if (list.hasMore)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                8,
                AppDimens.screenPadding,
                20,
              ),
              child: PageHeader(
                title: AppStrings.blockedPeople,
                onBack: context.pop,
              ),
            ),
            Expanded(
              child: RefreshIndicator(onRefresh: notifier.load, child: body),
            ),
          ],
        ),
      ),
    );
  }
}
