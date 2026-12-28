import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/app/theme/app_text.dart';
import 'package:waqt/core/utils/translations.dart';

/// A month's name between arrows, with the weekday letters below.
class MonthHeader extends ConsumerWidget {
  const MonthHeader({
    super.key,
    required this.title,
    required this.onPrevious,
    required this.onNext,
    this.onToday,
  });

  final String title;
  final VoidCallback onPrevious;

  /// Null when there is no later month to show.
  final VoidCallback? onNext;

  /// Shows a button back to today when set.
  final VoidCallback? onToday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(translationProvider);
    return Column(
      spacing: 4,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: t('previous_month'),
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left),
              color: AppColors.textMuted,
            ),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.rowLabel,
              ),
            ),
            if (onToday != null)
              TextButton(
                onPressed: onToday,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.gold,
                  backgroundColor: AppColors.card,
                ),
                child: Text(t('today')),
              ),
            IconButton(
              tooltip: t('next_month'),
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right),
              color: AppColors.textMuted,
              disabledColor: AppColors.line,
            ),
          ],
        ),
        Row(
          children: [
            for (final letter in weekdayLetters(t))
              Expanded(
                child: Center(child: Text(letter, style: AppText.caption)),
              ),
          ],
        ),
      ],
    );
  }
}
