import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors;

/// Blue "Swipe to enter CardCircle" slider. Drag the card to the end.
/// [onDone] returns false when it failed -> the card slides back.
class SwipeToEnter extends StatefulWidget {
  const SwipeToEnter({super.key, required this.label, required this.onDone});

  final String label;
  final Future<bool> Function() onDone;

  @override
  State<SwipeToEnter> createState() => _SwipeToEnterState();
}

class _SwipeToEnterState extends State<SwipeToEnter>
    with SingleTickerProviderStateMixin {
  late final _position = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );
  bool _done = false;

  static const double _height = 60;
  static const double _knobW = 68;
  static const double _knobH = 46;
  static const double _inset = 7;
  static const double _doneAt = 0.8;

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  void _onDragEnd(DragEndDetails details) {
    if (_done) return;
    final fling =
        details.primaryVelocity != null && details.primaryVelocity! > 800;
    if (_position.value >= _doneAt || fling) {
      _done = true;
      _position.animateTo(1).whenComplete(_finish);
    } else {
      _position.animateBack(0, curve: Curves.easeOut);
    }
  }

  Future<void> _finish() async {
    final ok = await widget.onDone();
    if (ok || !mounted) return;
    _done = false;
    _position.animateBack(0, curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      onTap: () {
        if (_done) return;
        _done = true;
        _finish();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final travel = constraints.maxWidth - _knobW - _inset * 2;
          return GestureDetector(
            onHorizontalDragUpdate: (d) {
              if (_done) return;
              _position.value += d.delta.dx / travel;
            },
            onHorizontalDragEnd: _onDragEnd,
            child: Container(
              height: _height,
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(_height / 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withAlpha(70),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: AnimatedBuilder(
                animation: _position,
                builder: (context, _) {
                  final t = _position.value;
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Label fades as the card moves.
                      Opacity(
                        opacity: (1 - t * 1.5).clamp(0.0, 1.0),
                        child: Padding(
                          padding: const EdgeInsets.only(left: _knobW),
                          child: Text(
                            widget.label,
                            style: const TextStyle(
                              color: AppColors.colorWhite,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 22,
                        child: Icon(
                          Icons.keyboard_double_arrow_right_rounded,
                          size: 20,
                          color: AppColors.colorWhite.withAlpha(110),
                        ),
                      ),
                      Positioned(
                        left: _inset + travel * t,
                        child: Transform.rotate(
                          angle: -0.12 * (1 - t),
                          child: const _CardKnob(width: _knobW, height: _knobH),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

/// White card with the blue "C" mark and a gold chip.
class _CardKnob extends StatelessWidget {
  const _CardKnob({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: AppColors.colorBlack.withAlpha(40),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 6,
            top: 4,
            child: Text(
              'C',
              style: TextStyle(
                color: AppColors.primaryColor,
                fontSize: height * 0.5,
                height: 1,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Positioned(
            left: 11,
            top: height * 0.45,
            child: Container(
              width: 12,
              height: 10,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: const LinearGradient(
                  colors: [Color(0xFFF3DA8C), Color(0xFFC9A24A)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
