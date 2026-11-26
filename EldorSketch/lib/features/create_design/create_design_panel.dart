import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/services/eldor_api.dart';
import '../workspace/workspace_controller.dart';
import 'create_design_controller.dart';
import 'upload_area.dart';

void showCreateDesign(BuildContext context) {
  final mq = MediaQuery.of(context);
  if (mq.size.width >= 900) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: SizedBox(
          width: (mq.size.width - 48).clamp(0, 1040).toDouble(),
          height: (mq.size.height - 48).clamp(0, 700).toDouble(),
          child: const CreateDesignPanel(wide: true),
        ),
      ),
    );
  } else {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => SizedBox(
          height: mq.size.height * .9,
          child: const CreateDesignPanel(wide: false)),
    );
  }
}

class CreateDesignPanel extends StatelessWidget {
  const CreateDesignPanel({super.key, required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 8, 8),
          child: Row(children: [
            const Text('Create Design',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const Spacer(),
            IconButton(
                tooltip: 'Close',
                onPressed: Get.back,
                icon: const Icon(Icons.close)),
          ]),
        ),
        const Divider(height: 1),
        Expanded(
          child: wide
              ? const Row(children: [
                  Expanded(
                      child: SingleChildScrollView(
                          padding: EdgeInsets.all(24), child: _Settings())),
                  VerticalDivider(width: 1),
                  Expanded(child: _Preview()),
                ])
              : const SingleChildScrollView(
                  padding: EdgeInsets.all(20), child: _Settings()),
        ),
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.child);
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          child,
        ]),
      );
}

class _Label extends StatelessWidget {
  const _Label(this.t);
  final String t;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Text(t,
            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      );
}

class _Settings extends StatelessWidget {
  const _Settings();
  @override
  Widget build(BuildContext context) {
    final c = Get.find<CreateDesignController>();
    final ws = Get.find<WorkspaceController>();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Section(
        '1. Add a room photo',
        Obx(() =>
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                      value: 'upload',
                      icon: Icon(Icons.photo_outlined),
                      label: Text('Photo')),
                  ButtonSegment(
                      value: 'describe',
                      icon: Icon(Icons.edit_note),
                      label: Text('Describe')),
                  ButtonSegment(
                      value: 'plan',
                      icon: Icon(Icons.architecture),
                      label: Text('Floor plan')),
                ],
                selected: {c.mode.value},
                onSelectionChanged: (s) => c.mode.value = s.first,
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: AppColors.sage,
                  selectedForegroundColor: AppColors.forest,
                  foregroundColor: AppColors.forest,
                ),
              ),
              const SizedBox(height: 12),
              if (c.mode.value != 'plan')
                UploadArea(
                  bytes: c.imageBytes.value,
                  onBrowse: c.pickImage,
                  onRemove: c.removeImage,
                  onDrop: c.setImage,
                ),
              if (c.mode.value == 'describe')
                const Text(
                    'A room photo is required. Add one here, then describe your design below.',
                    style: TextStyle(color: AppColors.muted))
              else if (c.mode.value == 'plan')
                const Text('Floor plan uploads are coming soon.',
                    style: TextStyle(color: AppColors.muted)),
            ])),
      ),
      _Section(
        '2. Design preferences',
        Obx(() =>
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const _Label('Room type'),
              OptionChips(
                  options: roomTypes,
                  selected: c.roomType.value,
                  onSelected: (v) => c.roomType.value = v),
              const _Label('Design style'),
              OptionChips(
                  options: designStyles,
                  selected: c.style.value,
                  onSelected: (v) => c.style.value = v),
              const _Label('Mood'),
              OptionChips(
                  options: moods,
                  selected: c.mood.value,
                  onSelected: (v) => c.mood.value = v),
              const _Label('Budget (optional)'),
              OptionChips(
                  options: budgets,
                  selected: c.budget.value,
                  onSelected: (v) => c.budget.value = v),
              const _Label('Furnishing (optional)'),
              OptionChips(
                  options: furnishings,
                  selected: c.furnishing.value,
                  onSelected: (v) => c.furnishing.value = v),
            ])),
      ),
      _Section(
        '3. AI prompt',
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(
            controller: c.prompt,
            minLines: 4,
            maxLines: 6,
            decoration: const InputDecoration(hintText: promptHint),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in promptSuggestions)
              ActionChip(
                label: Text(s.$1),
                backgroundColor: AppColors.sage,
                side: BorderSide.none,
                onPressed: () => c.prompt.text = s.$2,
              ),
          ]),
        ]),
      ),
      Obx(() => c.error.value == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(c.error.value!,
                  style: const TextStyle(color: AppColors.error, fontSize: 13)),
            )),
      Obx(() => ws.generating.value
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              LinearProgressIndicator(
                  value: ws.progress.value == 0 ? null : ws.progress.value,
                  color: AppColors.forest,
                  backgroundColor: AppColors.sage,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(6)),
              const SizedBox(height: 8),
              const Text('Generating your design...',
                  style: TextStyle(fontSize: 13)),
            ])
          : TintedButton(
              label: 'Generate Design',
              icon: Icons.auto_awesome_outlined,
              primary: true,
              expand: true,
              onPressed: () => _submitWithUpgradePrompt(context, c))),
    ]);
  }
}

Future<void> _submitWithUpgradePrompt(
  BuildContext context,
  CreateDesignController controller,
) async {
  try {
    await controller.submit();
  } on PaymentRequiredException {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => const _UpgradePrompt(),
    );
  }
}

class _UpgradePrompt extends StatelessWidget {
  const _UpgradePrompt();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: const BoxDecoration(
                  color: AppColors.sage,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: AppColors.forest,
                  size: 28,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'You’ve used your free designs',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.forest,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Your 3 free Version 2 generations are complete. Upgrade to continue with Version 1 generations.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.muted,
                  height: 1.5,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.ivory,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: AppColors.muted, size: 19),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Payment setup is coming soon. No charge has been made.',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.forest,
                    foregroundColor: AppColors.ivory,
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Got it'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview();
  @override
  Widget build(BuildContext context) {
    final c = Get.find<CreateDesignController>();
    return Container(
      color: AppColors.ivory,
      padding: const EdgeInsets.all(24),
      child: Obx(() {
        final b = c.imageBytes.value;
        return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: b != null && c.mode.value != 'plan'
                  ? Image.memory(b, fit: BoxFit.contain)
                  : Container(
                      color: Colors.white,
                      alignment: Alignment.center,
                      child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.image_outlined,
                                size: 40, color: AppColors.muted),
                            SizedBox(height: 8),
                            Text('Your room preview appears here',
                                style: TextStyle(color: AppColors.muted)),
                          ]),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Text('${c.style.value} · ${c.roomType.value} · ${c.mood.value}',
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ]);
      }),
    );
  }
}
