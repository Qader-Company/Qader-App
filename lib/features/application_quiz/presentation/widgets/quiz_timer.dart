import 'dart:async';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../core/resources/app_colors.dart';

/// Time left until [expiresAt]: calm at first, amber for the last five
/// minutes and red for the last one. Only this chip rebuilds every second.
class QuizTimer extends StatefulWidget {
  const QuizTimer({super.key, required this.expiresAt});
  final DateTime expiresAt;
  @override
  State<QuizTimer> createState() => _QuizTimerState();
}

class _QuizTimerState extends State<QuizTimer> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final time = widget.expiresAt.difference(DateTime.now());
    // Rounded up, so a fresh 30 minutes reads 30:00.
    final left = time.isNegative ? 0 : (time.inMilliseconds / 1000).ceil();
    final (color, background) = switch (left) {
      <= 60 => (AppColors.red600, AppColors.red50),
      <= 300 => (AppColors.amber700, AppColors.amber50),
      _ => (AppColors.primary, AppColors.blueSoft),
    };
    return Semantics(
      label: 'quiz_time_left'.tr(context: context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.timer_outlined, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              formatQuizTime(left),
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w600,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `mm:ss`, or `h:mm:ss` from one hour.
String formatQuizTime(int seconds) {
  String two(int value) => '$value'.padLeft(2, '0');
  final minutes = seconds ~/ 60;
  final end = two(seconds % 60);
  return minutes < 60
      ? '${two(minutes)}:$end'
      : '${minutes ~/ 60}:${two(minutes % 60)}:$end';
}
