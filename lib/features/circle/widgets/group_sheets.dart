import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../core/error/api_error.dart';
import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../../../shared/confirm_dialog.dart' show showConfirmDialog;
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
}) => _showSheet(context, _GroupFormSheet(friends: friends));

/// Tap a group: rename it, change its members (PATCH /me/groups/{id}) or
/// delete it (DELETE /me/groups/{id}).
Future<void> showEditGroupSheet(
  BuildContext context, {
  required CircleGroup group,
  required List<CircleFriend> friends,
}) => _showSheet(context, _GroupFormSheet(friends: friends, group: group));

Future<void> _showSheet(BuildContext context, Widget sheet) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => sheet,
  );
}

/// New group, or edit [group] when given.
class _GroupFormSheet extends ConsumerStatefulWidget {
  const _GroupFormSheet({required this.friends, this.group});

  final List<CircleFriend> friends;
  final CircleGroup? group;

  @override
  ConsumerState<_GroupFormSheet> createState() => _GroupFormSheetState();
}

class _GroupFormSheetState extends ConsumerState<_GroupFormSheet> {
  late final _name = TextEditingController(text: widget.group?.name);
  final _selected = <String>{};
  bool _saving = false;
  bool _deleting = false;
  String? _error;

  /// Edit: the group's members, loaded from GET /me/groups/{id}.
  bool _loading = false;
  List<CircleFriend> _members = const [];
  Set<String> _initialIds = const {};

  /// New group: one key per attempt; kept across retries of the same group.
  String _key = GroupService.newIdempotencyKey();

  bool get _isEdit => widget.group != null;
  bool get _busy => _saving || _deleting;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _loadMembers();
  }

  Future<void> _loadMembers() async {
    setState(() => _loading = true);
    final detail = await ref
        .read(groupsProvider.notifier)
        .detail(widget.group!.id);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (detail == null) return;
      _members = [for (final m in detail.members) _friendOf(m.user)];
      _initialIds = {for (final m in _members) m.id};
      _selected.addAll(_initialIds);
      if (_name.text.trim().isEmpty) _name.text = detail.group.name;
    });
  }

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

  bool get _changed =>
      _name.text.trim() != widget.group?.name ||
      _selected.length != _initialIds.length ||
      !_selected.containsAll(_initialIds);

  void _toggle(String id) => setState(() {
    _selected.contains(id) ? _selected.remove(id) : _selected.add(id);
    _key = GroupService.newIdempotencyKey(); // different request now
    _error = null;
  });

  Future<void> _done() async {
    if (!_ok || _busy) return;
    if (_isEdit && !_changed) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final groups = ref.read(groupsProvider.notifier);
    final name = _name.text.trim();
    final error = _isEdit
        ? await groups.update(
            widget.group!.id,
            name: name,
            memberIds: _selected.toList(),
          )
        : await groups.create(
            name: name,
            memberIds: _selected.toList(),
            idempotencyKey: _key,
          );
    if (!mounted) return;
    if (error == null) {
      if (_isEdit) MessageUtils().showSuccessMessage(AppStrings.groupUpdated);
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _saving = false;
      if (error.code == ApiError.notFollowing && error.userIds.isNotEmpty) {
        final names = [
          for (final f in _people)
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

  Future<void> _delete() async {
    if (_busy) return;
    final ok = await showConfirmDialog(
      context,
      title: AppStrings.deleteGroupTitle,
      message: AppStrings.deleteGroupBody,
      confirmLabel: AppStrings.deleteGroup,
      icon: Icons.delete_outline_rounded,
    );
    if (!ok || !mounted) return;
    setState(() {
      _deleting = true;
      _error = null;
    });
    final error = await ref
        .read(groupsProvider.notifier)
        .delete(widget.group!.id);
    if (!mounted) return;
    if (error == null) {
      MessageUtils().showSuccessMessage(AppStrings.groupDeleted);
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _deleting = false;
      _error = error.message;
    });
  }

  /// People the user follows first, then members no longer in the circle
  /// list (still shown so they can be removed), then followers the user
  /// doesn't follow (greyed out: they can't be added, NOT_FOLLOWING).
  List<CircleFriend> get _people {
    final ids = {for (final f in widget.friends) f.id};
    return [
      ...widget.friends.where((f) => f.youFollow),
      ..._members.where((m) => !ids.contains(m.id)),
      ...widget.friends.where((f) => !f.youFollow),
    ];
  }

  static CircleFriend _friendOf(CirclePerson p) => CircleFriend(
    id: p.id,
    name: p.displayName,
    username: p.username,
    photoUrl: p.photoUrl,
    cards: const [],
  );

  @override
  Widget build(BuildContext context) {
    final people = _people;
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
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isEdit ? AppStrings.editGroup : AppStrings.newGroup,
                  style: const TextStyle(
                    color: AppColors.textHeading,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                const _Label(AppStrings.groupName),
                TextField(
                  controller: _name,
                  enabled: !_busy,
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
                    disabledBorder: _border(AppColors.borderColor),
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
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (people.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      AppStrings.noFriendsForGroup,
                      style: TextStyle(color: AppColors.textHint, fontSize: 14),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: people.length,
                      itemBuilder: (_, i) {
                        final f = people[i];
                        // Members stay toggleable even if the circle list
                        // no longer marks them as followed.
                        final canPick =
                            f.youFollow || _initialIds.contains(f.id);
                        return _PickRow(
                          friend: f,
                          canPick: canPick,
                          selected: _selected.contains(f.id),
                          onTap: _busy || !canPick ? null : () => _toggle(f.id),
                        );
                      },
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
                  isEnabled: _ok && !_loading && !_deleting,
                  showLoader: _saving,
                  action: _done,
                ),
                if (_isEdit)
                  TextButton(
                    onPressed: _busy ? null : _delete,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                      minimumSize: const Size.fromHeight(44),
                    ),
                    child: _deleting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.error,
                            ),
                          )
                        : const Text(
                            AppStrings.deleteGroup,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  )
                else
                  const SizedBox(height: 8),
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

/// Avatar, name, "@username" and a square check on the right.
class _PickRow extends StatelessWidget {
  const _PickRow({
    required this.friend,
    required this.canPick,
    required this.selected,
    required this.onTap,
  });

  final CircleFriend friend;
  final bool canPick;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final sub = !canPick
        ? AppStrings.followBackToAdd
        : friend.username != null
        ? '@${friend.username}'
        : null;
    return Opacity(
      opacity: canPick ? 1 : 0.5,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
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
              if (canPick) _Check(on: selected),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rounded-square checkbox.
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
        borderRadius: BorderRadius.circular(7),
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
