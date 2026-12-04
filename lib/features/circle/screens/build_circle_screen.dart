import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_dimens.dart' show AppDimens;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/list_group.dart';
import '../../../shared/page_header.dart' show PageHeader;
import '../../../shared/search_field.dart' show SearchField;
import '../models/circle_person.dart';
import '../provider/build_circle_provider.dart';
import '../widgets/circle_tiles.dart';
import '../widgets/person_row.dart';
import '../widgets/swipe_to_enter.dart';

/// Figma "Build your circle" (Home -> Step 2).
/// States: before sync (Sync contacts) -> contacts list -> search results.
///
/// [isSetup] false ("Add people", route /add-people): opened after step 2 is
/// done, e.g. from Your circle. Same lists, without the step header, Skip
/// and "Swipe to enter". Contacts synced before are synced again on open.
class BuildCircleScreen extends ConsumerWidget {
  const BuildCircleScreen({super.key, this.isSetup = true});

  final bool isSetup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(buildCircleProvider);
    final notifier = ref.read(buildCircleProvider.notifier);

    PersonRow row(CirclePerson p) => PersonRow(
      key: ValueKey(p.id),
      person: p,
      isRequested: state.requested.contains(p.id),
      isFollowing: state.following.contains(p.id),
      isInvited: state.invited.contains(p.id),
      onFollow: () => notifier.toggleFollow(p.id),
      onInvite: () => notifier.invite(p),
    );

    final requestedLabel = state.requested.isEmpty
        ? null
        : '${state.requested.length} ${AppStrings.requested}';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            8,
            AppDimens.screenPadding,
            24,
          ),
          children: [
            if (isSetup) ...[
              SetupHeader(
                label: AppStrings.stepTwoOfTwo,
                onBack: context.pop,
                onSkip: () async {
                  final ok = await notifier.skip();
                  if (ok && context.mounted) context.pop();
                },
              ),
              const SizedBox(height: 16),
              const _StepBars(total: 2, done: 2),
              const SizedBox(height: 24),
              const SetupTitle(
                title: AppStrings.buildYourCircle,
                subtitle: AppStrings.buildCircleSubtitle,
              ),
            ] else ...[
              PageHeader(title: AppStrings.addPeople, onBack: context.pop),
              const SizedBox(height: 12),
              const Text(
                AppStrings.addPeopleSubtitle,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 20),
            SearchField(
              hint: AppStrings.usernameOrPhone,
              onChanged: notifier.search,
            ),
            const SizedBox(height: 14),
            if (state.hasQuery) ...[
              const SizedBox(height: 8),
              const SectionLabel(AppStrings.searchResults),
              if (state.isSearching && state.results.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 14),
                  child: Center(
                    child: SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  ),
                )
              else if (state.results.isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(4, 0, 4, 14),
                  child: Text(
                    AppStrings.noPeopleFound,
                    style: TextStyle(color: AppColors.textHint, fontSize: 13),
                  ),
                )
              else ...[
                ListGroup(children: [for (final p in state.results) row(p)]),
                const SizedBox(height: 14),
              ],
            ] else if (!state.isSynced) ...[
              SyncContactsTile(
                isLoading: state.isSyncing,
                needsSettings: state.contactsBlocked,
                onSync: notifier.syncContacts,
              ),
              const SizedBox(height: 12),
            ] else ...[
              const SizedBox(height: 8),
              if (state.onApp.isNotEmpty) ...[
                SectionLabel(
                  AppStrings.fromYourContacts,
                  trailing: requestedLabel,
                ),
                ListGroup(children: [for (final p in state.onApp) row(p)]),
                const SizedBox(height: 22),
              ],
              if (state.notOnApp.isNotEmpty) ...[
                const SectionLabel(AppStrings.notOnCardCircleYet),
                ListGroup(children: [for (final p in state.notOnApp) row(p)]),
                const SizedBox(height: 12),
              ],
              if (state.onApp.isEmpty && state.notOnApp.isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(4, 0, 4, 14),
                  child: Text(
                    AppStrings.noContactsFound,
                    style: TextStyle(color: AppColors.textHint, fontSize: 13),
                  ),
                ),
            ],
            InviteLinkTile(onTap: notifier.invite),
            const SizedBox(height: 14),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                AppStrings.circleFootnote,
                style: TextStyle(
                  color: AppColors.textHint,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: !isSetup
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                8,
                AppDimens.screenPadding,
                16,
              ),
              child: SwipeToEnter(
                label: AppStrings.swipeToEnter,
                onDone: () async {
                  final ok = await notifier.enter();
                  if (ok && context.mounted) context.pop();
                  return ok;
                },
              ),
            ),
    );
  }
}

/// Two blue bars under the header ("Step 2 of 2").
class _StepBars extends StatelessWidget {
  const _StepBars({required this.total, required this.done});

  final int total;
  final int done;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 5,
              decoration: BoxDecoration(
                color: i < done
                    ? AppColors.primaryColor
                    : AppColors.primaryColor.withAlpha(40),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
