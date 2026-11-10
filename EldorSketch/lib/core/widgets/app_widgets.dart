import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';
import '../../data/models/scene_snapshot.dart';

class TintedButton extends StatelessWidget {
  const TintedButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.primary = false,
    this.expand = false,
  });
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool primary;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      backgroundColor: primary ? AppColors.forest : AppColors.sage,
      foregroundColor: primary ? AppColors.ivory : AppColors.forest,
      disabledBackgroundColor: AppColors.border.withAlpha(120),
      disabledForegroundColor: AppColors.muted,
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
    );
    final btn = icon == null
        ? FilledButton(onPressed: onPressed, style: style, child: Text(label))
        : FilledButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: 18),
            label: Text(label));
    return expand ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}

class PaletteSwatch extends StatelessWidget {
  const PaletteSwatch({
    super.key,
    required this.color,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.showHex = true,
    this.size = 44,
  });
  final Color color;
  final String label;
  final bool selected;
  final bool showHex;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label color ${hexOf(color)}',
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: Border.all(
                    color: selected ? AppColors.forest : AppColors.border,
                    width: selected ? 2.5 : 1),
              ),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            if (showHex)
              Text(hexOf(color),
                  style: const TextStyle(fontSize: 11, color: AppColors.muted)),
          ]),
        ),
      ),
    );
  }
}

class OptionChips extends StatelessWidget {
  const OptionChips(
      {super.key, required this.options, required this.selected, required this.onSelected});
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in options)
          ChoiceChip(
            label: Text(o),
            selected: o == selected,
            showCheckmark: false,
            selectedColor: AppColors.sage,
            backgroundColor: Colors.white,
            side: BorderSide(
                color: o == selected ? AppColors.forest.withAlpha(110) : AppColors.border),
            labelStyle: TextStyle(
                fontSize: 13,
                color: AppColors.forest,
                fontWeight: o == selected ? FontWeight.w600 : FontWeight.w400),
            onSelected: (_) => onSelected(o),
          ),
      ],
    );
  }
}
