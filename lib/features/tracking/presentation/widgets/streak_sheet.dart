import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/app/theme/app_text.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/features/tracking/presentation/widgets/prayer_mat.dart';

Future<void> showStreakSheet(BuildContext context, int streak) =>
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      elevation: 0,
      isScrollControlled: true,
      builder: (_) => StreakSheet(streak: streak),
    );

/// The days in a row with all five prayers, over a prayer mat that unrolls.
class StreakSheet extends ConsumerStatefulWidget {
  const StreakSheet({super.key, required this.streak});

  final int streak;

  @override
  ConsumerState<StreakSheet> createState() => _StreakSheetState();
}

class _StreakSheetState extends ConsumerState<StreakSheet>
    with TickerProviderStateMixin {
  late final _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );
  late final _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );
  // Waits for the sheet to slide up.
  late final _unroll = CurvedAnimation(
    parent: _open,
    curve: const Interval(0.15, 0.8, curve: Curves.easeInOutCubic),
  );
  late final _text = CurvedAnimation(
    parent: _open,
    curve: const Interval(0.6, 1, curve: Curves.easeOutCubic),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _open.value = 1;
      _glow.stop();
    } else if (!_glow.isAnimating) {
      _open.forward();
      _glow.repeat();
    }
  }

  @override
  void dispose() {
    _unroll.dispose();
    _text.dispose();
    _open.dispose();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(translationProvider);

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.1,
            colors: [
              Color.lerp(AppColors.card, AppColors.gold, 0.4)!,
              AppColors.card,
            ],
          ),
        ),
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 36),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: Listenable.merge([_open, _glow]),
                      builder: (_, _) =>
                          PrayerMat(unrolled: _unroll.value, glow: _glow.value),
                    ),
                    FadeTransition(
                      opacity: _text,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.25),
                          end: Offset.zero,
                        ).animate(_text),
                        child: Column(
                          children: [
                            Text(
                              '${widget.streak}',
                              style: const TextStyle(
                                fontSize: 64,
                                height: 1.15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.gold,
                              ),
                            ),
                            Text(
                              t('streak_day').toUpperCase(),
                              textAlign: TextAlign.center,
                              style: AppText.rowLabel.copyWith(
                                color: AppColors.gold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              t('streak_line'),
                              textAlign: TextAlign.center,
                              style: AppText.body.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              top: 12,
              start: 12,
              child: IconButton.filled(
                tooltip: t('close'),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  foregroundColor: AppColors.textPrimary,
                ),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
