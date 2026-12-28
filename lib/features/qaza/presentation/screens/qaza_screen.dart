import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/app/theme/app_text.dart';
import 'package:waqt/core/utils/translations.dart';
import 'package:waqt/core/widgets/app_page.dart';
import 'package:waqt/core/widgets/step_row.dart';
import 'package:waqt/features/qaza/providers/qaza_provider.dart';

class QazaScreen extends ConsumerWidget {
  const QazaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(translationProvider);
    final notifier = ref.read(qazaProvider.notifier);

    void change(String prayer, int delta) {
      HapticFeedback.selectionClick();
      notifier.change(prayer, delta);
    }

    Future<int?> ask(String title, [int? initial]) => showDialog<int>(
      context: context,
      builder: (_) => _NumberDialog(
        title: title,
        initial: initial,
        save: t('save'),
        cancel: t('cancel'),
      ),
    );

    return Scaffold(
      appBar: AppBar(),
      body: AppPage(
        children: [
          Text(t('qaza'), style: AppText.title),
          _Total(count: ref.watch(qazaTotalProvider), label: t('qaza_left')),
          Text(t('qaza_desc'), style: AppText.body),
          Column(
            spacing: 8,
            children: [
              for (final MapEntry(:key, :value)
                  in ref.watch(qazaProvider).entries)
                StepRow(
                  label: t(key),
                  value: '$value',
                  changed: value > 0,
                  onMinus: () => change(key, -1),
                  onPlus: () => change(key, 1),
                  onTap: () async {
                    final count = await ask(t(key), value);
                    if (count != null) notifier.set(key, count);
                  },
                ),
            ],
          ),
          OutlinedButton(
            onPressed: () async {
              final days = await ask(t('qaza_days_title'));
              if (days != null) notifier.addDays(days);
            },
            child: Text(t('qaza_add_days')),
          ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.count, required this.label});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.hero,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          TweenAnimationBuilder<int>(
            tween: IntTween(end: count),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (_, shown, _) => Text(
              '$shown',
              style: const TextStyle(
                fontSize: 48,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: AppColors.gold,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Text(label, style: AppText.rowLabel),
        ],
      ),
    ),
  );
}

class _NumberDialog extends StatefulWidget {
  const _NumberDialog({
    required this.title,
    required this.initial,
    required this.save,
    required this.cancel,
  });

  final String title;
  final int? initial;
  final String save;
  final String cancel;

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final _text = TextEditingController(text: '${widget.initial ?? ''}')
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: '${widget.initial ?? ''}'.length,
    );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(int.tryParse(_text.text));

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: AppColors.card,
    insetPadding: const EdgeInsets.symmetric(horizontal: 24),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(widget.title, style: AppText.rowLabel),
          TextField(
            controller: _text,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9]')),
              LengthLimitingTextInputFormatter(5),
            ],
            textAlign: TextAlign.center,
            style: AppText.title,
            decoration: const InputDecoration(hintText: '0'),
            onSubmitted: (_) => _save(),
          ),
          FilledButton(onPressed: _save, child: Text(widget.save)),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(widget.cancel),
          ),
        ],
      ),
    ),
  );
}
