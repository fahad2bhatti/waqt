import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:waqt/core/legal/legal_text.dart';
import 'package:waqt/core/storage/prefs.dart';
import 'package:waqt/core/widgets/waqt_mark.dart';
import 'package:waqt/core/utils/translations.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

// The mark's width on Android's launch screen, and beside 40px text.
const _launchWidth = 114.0;
const _letterWidth = 50.0;

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  // An Azan that launches the app waits for the splash, so keep this short.
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  late final _shrink = _phase(0.1, 0.36, Curves.easeInOutCubic);
  late final _blurOut = _phase(0.8, 1, Curves.easeIn);

  Animation<double> _phase(double begin, double end, Curve curve) =>
      CurvedAnimation(
        parent: _controller,
        curve: Interval(begin, end, curve: curve),
      );

  @override
  void initState() {
    super.initState();
    _controller.forward().whenComplete(() {
      final prefs = ref.read(prefsProvider);
      final accepted = prefs.getString(PrefKeys.termsAccepted) == kTermsVersion;
      final onboarded = prefs.getBool(PrefKeys.onboarded) ?? false;
      if (!accepted) {
        context.go('/agreement');
      } else {
        context.go(onboarded ? '/home' : '/onboarding');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Letter [index] of the name, written after the ones before it.
  Widget _letter(String letter, int index, double gap) {
    final begin = 0.3 + index * 0.1;
    final shown = Interval(
      begin,
      begin + 0.13,
      curve: Curves.easeOutCubic,
    ).transform(_controller.value);
    // Growing from zero width slides the centred mark aside.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: shown,
      child: Opacity(
        opacity: shown,
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: index == 0 ? gap : 0),
          child: Text(
            letter,
            textScaler: TextScaler.noScaling, // part of the logo
            style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = ref.watch(translationProvider)('app_title');
    // The mark is the W of "Waqt". Urdu letters join, so that name is written
    // whole, beside the mark.
    final urdu = Directionality.of(context) == TextDirection.rtl;
    final letters = urdu ? [name] : name.substring(1).split('');

    return Scaffold(
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final blur = _blurOut.value * 24;
            return Opacity(
              opacity: 1 - _blurOut.value,
              child: ImageFiltered(
                enabled: blur > 0,
                imageFilter: ImageFilter.blur(
                  sigmaX: blur,
                  sigmaY: blur,
                  tileMode: TileMode.decal,
                ),
                child: Semantics(
                  label: name,
                  excludeSemantics: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Raised as it shrinks, to stand on the text baseline.
                      Transform.translate(
                        offset: Offset(0, -8 * _shrink.value),
                        child: WaqtMark(
                          width: lerpDouble(
                            _launchWidth,
                            _letterWidth,
                            _shrink.value,
                          )!,
                          height: 48,
                        ),
                      ),
                      for (final (i, letter) in letters.indexed)
                        _letter(letter, i, urdu ? 12 : 2),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
