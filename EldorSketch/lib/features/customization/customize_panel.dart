import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../palette/palette_panel.dart';
import '../workspace/workspace_controller.dart';

const _labels = {
  'wall': 'Wall',
  'sofa': 'Sofa',
  'floor': 'Floor',
  'lighting': 'Lighting',
  'curtain': 'Curtains',
  'decor': 'Decor',
};

class CustomizePanel extends StatelessWidget {
  const CustomizePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<WorkspaceController>();
    return Obx(() {
      final sel = c.selected.value;
      final s = c.scene.value;
      final pending = c.pendingRegen;

      Widget group(String title, Widget child, {bool regen = false}) =>
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              if (regen)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(10)),
                  child: const Text('Needs regeneration',
                      style: TextStyle(fontSize: 10, color: AppColors.muted)),
                ),
            ]),
            const SizedBox(height: 8),
            child,
          ]);

      Widget linked(int i, String title) => Row(children: [
            Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                    color: s.palette[i],
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border))),
            const SizedBox(width: 10),
            Expanded(
                child: Text('$title, linked to ${paletteNames[i]}',
                    style: const TextStyle(fontSize: 13))),
            TextButton(
                onPressed: () => pickPaletteColor(context, i),
                child: const Text('Edit')),
          ]);

      Widget chips(String key, List<String> opts) => OptionChips(
          options: opts,
          selected: s.options[key] ?? opts.first,
          onSelected: (v) => c.setOption(key, v));

      Widget controls() {
        switch (sel) {
          case 'wall':
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  linked(0, 'Wall color'),
                  const SizedBox(height: 16),
                  group('Finish',
                      chips('wallFinish', ['Matte', 'Satin', 'Limewash']),
                      regen: true),
                ]);
          case 'sofa':
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  linked(1, 'Upholstery color'),
                  const SizedBox(height: 16),
                  group(
                      'Material',
                      chips('sofaMaterial',
                          ['Linen', 'Velvet', 'Boucle', 'Leather']),
                      regen: true),
                ]);
          case 'floor':
            return group('Flooring type',
                chips('floor', ['Oak', 'Walnut', 'Pale ash', 'Concrete']));
          case 'lighting':
            return group(
                'Lighting warmth',
                Row(children: [
                  const Text('Cool', style: TextStyle(fontSize: 12)),
                  Expanded(
                      child: Slider(value: s.warmth, onChanged: c.setWarmth)),
                  const Text('Warm', style: TextStyle(fontSize: 12)),
                ]));
          case 'curtain':
            return group('Curtain material',
                chips('curtain', ['Sheer', 'Linen', 'Velvet']));
          case 'decor':
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  linked(2, 'Cushions and lampshade'),
                  const SizedBox(height: 16),
                  group('Decor style',
                      chips('decorStyle', ['Minimal', 'Layered', 'Botanical']),
                      regen: true),
                ]);
          default:
            return const Text('Tap an item in the room, or choose one above.',
                style: TextStyle(fontSize: 13, color: AppColors.muted));
        }
      }

      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Customize',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        OptionChips(
          options: _labels.values.toList(),
          selected: sel == null ? '' : _labels[sel]!,
          onSelected: (l) =>
              c.select(_labels.entries.firstWhere((e) => e.value == l).key),
        ),
        const SizedBox(height: 16),
        controls(),
        if (c.project.value?.isDemo == false) ...[
          const SizedBox(height: 12),
          const Text(
            'Material and lighting adjustments are local previews; the API does not save these settings.',
            style: TextStyle(fontSize: 11, color: AppColors.muted),
          ),
        ],
        if (pending.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: AppColors.sage,
                borderRadius: BorderRadius.circular(AppTheme.radius)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  '${pending.length} change${pending.length > 1 ? 's' : ''} cannot be previewed here. '
                  'They take effect when the room is regenerated.',
                  style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 8),
              TintedButton(
                  label: 'Regenerate',
                  icon: Icons.auto_awesome_outlined,
                  onPressed: c.regenerate),
            ]),
          ),
        ],
      ]);
    });
  }
}
