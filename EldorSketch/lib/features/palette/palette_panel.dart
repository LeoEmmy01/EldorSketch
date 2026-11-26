import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:get/get.dart';
import '../../app/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../workspace/workspace_controller.dart';

const paletteNames = ['Primary', 'Secondary', 'Accent'];
const paletteUses = [
  'Walls and major surfaces',
  'Sofa upholstery and cabinetry',
  'Cushions, decor and lampshades',
];

Future<void> pickPaletteColor(BuildContext context, int i) async {
  final c = Get.find<WorkspaceController>();
  c.selectedSwatch.value = i;
  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('${paletteNames[i]} color'),
      content: SingleChildScrollView(
        child: ColorPicker(
          pickerColor: c.scene.value.palette[i],
          onColorChanged: (col) => c.setPaletteColor(i, col),
          enableAlpha: false,
          hexInputBar: true,
          labelTypes: const [],
          pickerAreaHeightPercent: .7,
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(ctx).pop(), child: const Text('Done'))
      ],
    ),
  );
}

class PalettePanel extends StatelessWidget {
  const PalettePanel({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<WorkspaceController>();
    return Obx(() {
      final pal = c.scene.value.palette;
      final sel = c.selectedSwatch.value;
      final dirty = c.dirty;
      final swatches = [
        for (var i = 0; i < 3; i++)
          PaletteSwatch(
            color: pal[i],
            label: paletteNames[i],
            selected: sel == i,
            showHex: !compact,
            size: compact ? 38 : 46,
            onTap: () => pickPaletteColor(context, i),
          ),
      ];
      if (compact) {
        return Row(children: [
          ...swatches,
          const Spacer(),
          IconButton(
              tooltip: 'Reset',
              onPressed: dirty ? c.reset : null,
              icon: const Icon(Icons.refresh)),
          TintedButton(
              label: 'Apply', primary: true, onPressed: dirty ? c.apply : null),
        ]);
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Palette',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: swatches),
        const SizedBox(height: 8),
        Text('${paletteNames[sel]}: ${paletteUses[sel]}',
            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: TintedButton(
                  label: 'Apply to Room',
                  primary: true,
                  onPressed: dirty ? c.apply : null)),
          const SizedBox(width: 8),
          TintedButton(
              label: 'Reset',
              icon: Icons.refresh,
              onPressed: dirty ? c.reset : null),
        ]),
        const SizedBox(height: 8),
        const Text(
            'The API saves palette colors as project settings; it does not recolor the generated photo.',
            style: TextStyle(fontSize: 11, color: AppColors.muted)),
      ]);
    });
  }
}
