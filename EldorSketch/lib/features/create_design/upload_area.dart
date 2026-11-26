import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';

class UploadArea extends StatefulWidget {
  const UploadArea({
    super.key,
    required this.bytes,
    required this.onBrowse,
    required this.onRemove,
    required this.onDrop,
  });
  final Uint8List? bytes;
  final VoidCallback onBrowse, onRemove;
  final void Function(Uint8List, String) onDrop;
  @override
  State<UploadArea> createState() => _UploadAreaState();
}

class _UploadAreaState extends State<UploadArea> {
  bool dragging = false;

  bool get _canDrop =>
      kIsWeb ||
      const {TargetPlatform.windows, TargetPlatform.macOS, TargetPlatform.linux}
          .contains(defaultTargetPlatform);

  @override
  Widget build(BuildContext context) {
    final has = widget.bytes != null;
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 220,
      decoration: BoxDecoration(
        color: dragging ? AppColors.sage : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border:
            Border.all(color: dragging ? AppColors.forest : AppColors.border),
      ),
      child: has
          ? Stack(fit: StackFit.expand, children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: ColoredBox(
                      color: AppColors.ivory,
                      child: Image.memory(widget.bytes!, fit: BoxFit.contain))),
              Positioned(
                right: 10,
                bottom: 10,
                child: Row(children: [
                  TintedButton(
                      label: 'Replace',
                      icon: Icons.swap_horiz,
                      onPressed: widget.onBrowse),
                  const SizedBox(width: 8),
                  TintedButton(
                      label: 'Remove',
                      icon: Icons.close,
                      onPressed: widget.onRemove),
                ]),
              ),
            ])
          : InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: widget.onBrowse,
              child: const Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.cloud_upload_outlined, size: 40),
                  SizedBox(height: 8),
                  Text('Drag and drop a room photo',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  Text('or browse files',
                      style: TextStyle(color: AppColors.muted)),
                  SizedBox(height: 8),
                  Text('JPG, PNG or WebP, up to 10 MB',
                      style: TextStyle(fontSize: 12, color: AppColors.muted)),
                ]),
              ),
            ),
    );
    if (!_canDrop) return box;
    return DropTarget(
      onDragEntered: (_) => setState(() => dragging = true),
      onDragExited: (_) => setState(() => dragging = false),
      onDragDone: (d) async {
        setState(() => dragging = false);
        if (d.files.isEmpty) return;
        final f = d.files.first;
        widget.onDrop(await f.readAsBytes(), f.name);
      },
      child: box,
    );
  }
}
