import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../core/error/api_error.dart';
import '../../../shared/custom_button.dart' show CustomButton;
import '../domain/services/group_service.dart' show GroupService;
import '../models/circle_person.dart';
import '../models/group.dart';
import '../provider/groups_provider.dart';
import 'person_row.dart' show PersonAvatar;

/// "N people".
String peopleCount(int n) =>
    '$n ${n == 1 ? AppStrings.personOne : AppStrings.personMany}';

/// "+" on Your circle: name + pick at least 2 friends -> POST /me/groups.
Future<void> showNewGroupSheet(
  BuildContext context, {
  required List<CircleFriend> friends,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _NewGroupSheet(friends: friends),
  );
}

class _NewGroupSheet extends ConsumerStatefulWidget {
  const _NewGroupSheet({required this.friends});

  final List<CircleFriend> friends;

  @override
  ConsumerState<_NewGroupSheet> createState() => _NewGroupSheetState();
}

class _NewGroupSheetState extends ConsumerState<_NewGroupSheet> {
  final _name = TextEditingController();
  final _selected = <String>{};
  bool _saving = false;
  String? _error;

  /// One key per attempt; kept across retries of the same group.
  String _key = GroupService.newIdempotencyKey();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _ok => _name.text.trim().isNotEmpty && _selected.length > 1;

  String get _buttonText => _ok
      ? AppStrings.done
      : _selected.length < 2
      ? AppStrings.pickTwoPeople
      : AppStrings.nameTheGroup;

  void _toggle(String id) => setState(() {
    _selected.contains(id) ? _selected.remove(id) : _selected.add(id);
    _key = GroupService.newIdempotencyKey(); // different request now
    _error = null;
  });

  Future<void> _done() async {
    if (!_ok || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await ref
        .read(groupsProvider.notifier)
        .create(
          name: _name.text.trim(),
          memberIds: _selected.toList(),
          idempotencyKey: _key,
        );
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _saving = false;
      if (error.code == ApiError.notFollowing && error.userIds.isNotEmpty) {
        final names = [
          for (final f in widget.friends)
            if (error.userIds.contains(f.id)) f.firstName,
        ];
        _selected.removeAll(error.userIds);
        _key = GroupService.newIdempotencyKey();
        _error = '${AppStrings.notFollowingMembers}${names.join(', ')}';
      } else {
        _error = error.message;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // People the user follows first; followers they don't follow can't be
    // added (NOT_FOLLOWING) and are shown greyed out.
    final friends = [
      ...widget.friends.where((f) => f.youFollow),
      ...widget.friends.where((f) => !f.youFollow),
    ];
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  AppStrings.newGroup,
                  style: TextStyle(
                    color: AppColors.textHeading,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                const _Label(AppStrings.groupName),
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(
                    color: AppColors.textHeading,
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    hintText: AppStrings.groupNameHint,
                    hintStyle: const TextStyle(color: AppColors.textHint),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    border: _border(AppColors.borderColor),
                    enabledBorder: _border(AppColors.borderColor),
                    focusedBorder: _border(AppColors.primaryColor),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const _Label(AppStrings.members),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '${_selected.length}',
                        style: const TextStyle(
                          color: AppColors.textHint,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (friends.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      AppStrings.noFriendsForGroup,
                      style: TextStyle(color: AppColors.textHint, fontSize: 14),
                    ),
                  )
                else
                  Flexible(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderColor),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: friends.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            indent: 62,
                            color: AppColors.dividerColor,
                          ),
                          itemBuilder: (_, i) {
                            final f = friends[i];
                            return _PickRow(
                              friend: f,
                              selected: _selected.contains(f.id),
                              onTap: _saving || !f.youFollow
                                  ? null
                                  : () => _toggle(f.id),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                CustomButton(
                  cMargin: EdgeInsets.zero,
                  borderRadius: 14,
                  text: _buttonText,
                  isEnabled: _ok,
                  showLoader: _saving,
                  action: _done,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static OutlineInputBorder _border(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: c),
  );
}

class _PickRow extends StatelessWidget {
  const _PickRow({
    required this.friend,
    required this.selected,
    required this.onTap,
  });

  final CircleFriend friend;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final sub = !friend.youFollow
        ? AppStrings.followBackToAdd
        : friend.username != null
        ? '@${friend.username}'
        : null;
    return Opacity(
      opacity: friend.youFollow ? 1 : 0.5,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            children: [
              PersonAvatar(
                initials: friend.initials,
                color: friend.color,
                photoUrl: friend.photoUrl,
                size: 36,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      friend.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textHeading,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (sub != null)
                      Text(
                        sub,
                        style: const TextStyle(
                          color: AppColors.textHint,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ),
              if (friend.youFollow) _Check(on: selected),
            ],
          ),
        ),
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? AppColors.primaryColor : AppColors.transparent,
        border: Border.all(
          color: on ? AppColors.primaryColor : AppColors.borderColor,
          width: 2,
        ),
      ),
      child: on
          ? const Icon(Icons.check_rounded, size: 16, color: AppColors.onColor)
          : null,
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Tap a group: its members (GET /me/groups/{id}).
/// Tapping a member closes the sheet and calls [onMember].
Future<void> showGroupSheet(
  BuildContext context, {
  required CircleGroup group,
  required ValueChanged<CirclePerson> onMember,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _GroupSheet(group: group, onMember: onMember),
  );
}

class _GroupSheet extends ConsumerStatefulWidget {
  const _GroupSheet({required this.group, required this.onMember});

  final CircleGroup group;
  final ValueChanged<CirclePerson> onMember;

  @override
  ConsumerState<_GroupSheet> createState() => _GroupSheetState();
}

class _GroupSheetState extends ConsumerState<_GroupSheet> {
  late final Future<GroupDetail?> _detail = ref
      .read(groupsProvider.notifier)
      .detail(widget.group.id);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: FutureBuilder<GroupDetail?>(
            future: _detail,
            builder: (context, snap) {
              final detail = snap.data;
              final members = detail?.members ?? const <GroupMember>[];
              final count = detail?.members.length ?? widget.group.memberCount;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    detail?.group.name ?? widget.group.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textHeading,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    peopleCount(count),
                    style: const TextStyle(
                      color: AppColors.textHint,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (snap.connectionState != ConnectionState.done)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (members.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        AppStrings.noMembers,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textHint,
                          fontSize: 14,
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (final m in members)
                            _MemberRow(
                              member: m,
                              onTap: () {
                                Navigator.of(context).pop();
                                widget.onMember(m.user);
                              },
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member, required this.onTap});

  final GroupMember member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = member.user;
    final n = member.sharedCardCount;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            PersonAvatar(
              initials: p.initials,
              color: p.color,
              photoUrl: p.photoUrl,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textHeading,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    [
                      if (p.username != null) '@${p.username}',
                      '$n ${n == 1 ? AppStrings.cardOne : AppStrings.cardMany}',
                    ].join(' · '),
                    style: const TextStyle(
                      color: AppColors.textHint,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}
