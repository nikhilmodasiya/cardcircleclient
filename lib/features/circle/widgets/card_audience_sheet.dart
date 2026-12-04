import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../core/utils/message_utils.dart' show MessageUtils;
import '../../../shared/card_art.dart' show CardArt;
import '../../../shared/custom_button.dart' show CustomButton;
import '../../cards/models/credit_card.dart';
import '../domain/repo/follow_repo.dart';
import '../models/follow.dart';
import 'person_row.dart' show PersonAvatar;

/// "Who sees this card": GET /me/cards/{id}/audience, tick followers,
/// PUT the exact list back.
Future<void> showCardAudienceSheet(BuildContext context, CreditCard card) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _CardAudienceSheet(card: card),
  );
}

class _CardAudienceSheet extends ConsumerStatefulWidget {
  const _CardAudienceSheet({required this.card});

  final CreditCard card;

  @override
  ConsumerState<_CardAudienceSheet> createState() => _CardAudienceSheetState();
}

class _CardAudienceSheetState extends ConsumerState<_CardAudienceSheet> {
  List<CardAudienceMember>? _members; // null while loading
  final _picked = <String>{};
  bool _saving = false;
  String? _error;

  FollowRepo get _repo => ref.read(followRepoProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    final result = await _repo.getCardAudience(widget.card.id);
    if (!mounted) return;
    result.fold(
      (members) => setState(() {
        _members = members;
        _picked
          ..clear()
          ..addAll([
            for (final m in members)
              if (m.shared) m.user.id,
          ]);
      }),
      (e) => setState(() => _error = e.message),
    );
  }

  Future<void> _save() async {
    final members = _members ?? const [];
    setState(() => _saving = true);
    final result = await _repo.setCardAudience(widget.card.id, [
      for (final m in members)
        if (_picked.contains(m.user.id)) m.user.id,
    ]);
    if (!mounted) return;
    setState(() => _saving = false);
    result.fold((_) {
      MessageUtils().showSuccessMessage(AppStrings.cardAudienceUpdated);
      Navigator.of(context).pop();
    }, (e) => MessageUtils().showErrorMessage(e.message));
  }

  void _toggle(String id) => setState(
    () => _picked.contains(id) ? _picked.remove(id) : _picked.add(id),
  );

  @override
  Widget build(BuildContext context) {
    final members = _members;
    final allPicked = members != null && _picked.length == members.length;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CardArt.of(widget.card, width: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          AppStrings.whoSeesThisCard,
                          style: TextStyle(
                            color: AppColors.textHeading,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${widget.card.name} · ${widget.card.bank}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textHint,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                AppStrings.whoSeesThisCardBody,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 18),
              if (_error != null)
                _Message(_error!, onRetry: _load)
              else if (members == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (members.isEmpty)
                const _Message(AppStrings.noFollowersYetToShare)
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_picked.length} ${AppStrings.of} '
                        '${members.length} ${AppStrings.followersSee}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() {
                        if (allPicked) {
                          _picked.clear();
                        } else {
                          _picked.addAll(members.map((m) => m.user.id));
                        }
                      }),
                      child: Text(
                        allPicked ? AppStrings.clearAll : AppStrings.selectAll,
                        style: const TextStyle(
                          color: AppColors.textLink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final m in members)
                        CheckboxListTile(
                          value: _picked.contains(m.user.id),
                          onChanged: (_) => _toggle(m.user.id),
                          contentPadding: EdgeInsets.zero,
                          activeColor: AppColors.primaryColor,
                          controlAffinity: ListTileControlAffinity.trailing,
                          secondary: PersonAvatar(
                            initials: m.user.initials,
                            color: m.user.color,
                            photoUrl: m.user.photoUrl,
                          ),
                          title: Text(
                            m.user.displayName,
                            style: const TextStyle(
                              color: AppColors.textHeading,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: m.user.username == null
                              ? null
                              : Text(
                                  '@${m.user.username}',
                                  style: const TextStyle(
                                    color: AppColors.textHint,
                                    fontSize: 13,
                                  ),
                                ),
                        ),
                    ],
                  ),
                ),
                CustomButton(
                  text: AppStrings.save,
                  showLoader: _saving,
                  cMargin: const EdgeInsets.only(top: 14),
                  borderRadius: 16,
                  action: _saving ? () {} : _save,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text, {this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textHint, fontSize: 14),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text(AppStrings.retry)),
        ],
      ),
    );
  }
}
