import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;
import '../../../app/app_strings.dart' show AppStrings;
import '../../../shared/list_group.dart' show SectionLabel;
import '../data/card_tips.dart';

/// "While you wait  1 / 9" + swipeable "Did you know" cards.
/// Moves to the next tip on its own every few seconds.
class DidYouKnowCarousel extends StatefulWidget {
  const DidYouKnowCarousel({super.key});

  @override
  State<DidYouKnowCarousel> createState() => _DidYouKnowCarouselState();
}

class _DidYouKnowCarouselState extends State<DidYouKnowCarousel> {
  final _controller = PageController();
  Timer? _timer;
  int _page = 0;

  static const _autoNext = Duration(seconds: 5);
  static const _tips = CardTips.all;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_autoNext, (_) {
      if (!_controller.hasClients) return;
      final next = (_page + 1) % _tips.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(
          AppStrings.whileYouWait,
          trailing: '${_page + 1} / ${_tips.length}',
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.colorWhite,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderColor),
          ),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Badge(),
              const SizedBox(height: 12),
              SizedBox(
                height: 112,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _tips.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) {
                    final (title, body) = _tips[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.colorBlack,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          body,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = 0; i < _tips.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 5),
                      width: i == _page ? 18 : 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? AppColors.primaryColor
                            : AppColors.borderColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            size: 13,
            color: AppColors.primaryColor,
          ),
          SizedBox(width: 5),
          Text(
            AppStrings.didYouKnow,
            style: TextStyle(
              color: AppColors.primaryColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
