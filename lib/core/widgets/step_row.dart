import 'package:flutter/material.dart';
import 'package:waqt/app/theme/app_colors.dart';
import 'package:waqt/core/widgets/app_row.dart';

/// A settings row with a value between − and + buttons.
class StepRow extends StatelessWidget {
  const StepRow({
    super.key,
    required this.label,
    required this.value,
    required this.changed,
    required this.onMinus,
    required this.onPlus,
    this.onTap,
  });

  final String label;
  final String value;

  /// Shows the value in gold.
  final bool changed;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppRow(
    label: label,
    onTap: onTap,
    trailing: Row(
      spacing: 12,
      children: [
        _StepButton(icon: Icons.remove, onPressed: onMinus),
        SizedBox(
          width: 64,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: changed ? AppColors.gold : AppColors.textMuted,
            ),
          ),
        ),
        _StepButton(icon: Icons.add, onPressed: onPlus),
      ],
    ),
  );
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon),
      iconSize: 16,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.line,
        foregroundColor: AppColors.textPrimary,
        fixedSize: const Size(40, 40),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
