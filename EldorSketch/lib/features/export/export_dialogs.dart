import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/widgets/app_widgets.dart';

void _toast(String m) => Get.snackbar('Maison AI', m,
    snackPosition: SnackPosition.BOTTOM, maxWidth: 420, margin: const EdgeInsets.all(16));

void showExportDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Export render'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        for (final f in ['PNG image', 'JPG image', 'PDF board'])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TintedButton(
              label: f,
              expand: true,
              icon: Icons.file_download_outlined,
              onPressed: () {
                Navigator.of(ctx).pop();
                _toast('Export is a prototype stub. Wire it to the saved render.');
              },
            ),
          ),
      ]),
      actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close'))],
    ),
  );
}

void showShareDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Share design'),
      content: const Text('Share links become available once projects sync to the backend.'),
      actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close'))],
    ),
  );
}
