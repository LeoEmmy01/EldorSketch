import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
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
        '1. Room photo (optional)',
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
                    'Add a photo to redesign an existing room, or leave it empty to create a new room from your description.',
                    style: TextStyle(color: AppColors.muted))
              else if (c.mode.value == 'upload')
                const Text(
                    'Optional: add a photo to redesign an existing room, or skip it to create a fresh design.',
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
    final upgraded = await showUpgradePrompt(context);
    if (upgraded != true || !context.mounted) return;
    try {
      await controller.submit();
    } on PaymentRequiredException {
      controller.error.value =
          'Your subscription is not active yet. Check payment status and try again.';
    }
  }
}

Future<bool?> showUpgradePrompt(BuildContext context) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _UpgradePrompt(),
    );

class _UpgradePrompt extends StatefulWidget {
  const _UpgradePrompt();

  @override
  State<_UpgradePrompt> createState() => _UpgradePromptState();
}

class _UpgradePromptState extends State<_UpgradePrompt> {
  bool _openingCheckout = false;
  bool _checkingPayment = false;
  String? _message;

  Future<void> _openCheckout() async {
    setState(() {
      _openingCheckout = true;
      _message = null;
    });
    try {
      final checkoutUrl = await Get.find<EldorApi>().createUpgradeCheckout();
      final launched = await launchUrl(
        checkoutUrl,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        throw const ApiException('Could not open Flutterwave checkout.');
      }
      if (!mounted) return;
      setState(() {
        _message = 'Checkout opened. Return here after payment to confirm it.';
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _message = error.message);
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() => _message = error.message ?? 'Could not open checkout.');
    } finally {
      if (mounted) setState(() => _openingCheckout = false);
    }
  }

  Future<void> _checkPayment() async {
    setState(() {
      _checkingPayment = true;
      _message = null;
    });
    try {
      final isPaid = await Get.find<EldorApi>().hasActiveSubscription();
      if (!mounted) return;
      if (isPaid) {
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          _message =
              'Payment is not confirmed yet. Wait a moment, then check again.';
        });
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _message = error.message);
    } finally {
      if (mounted) setState(() => _checkingPayment = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 520,
            maxHeight: MediaQuery.sizeOf(context).height * .9,
          ),
          child: Material(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Upgrade to EldorSketch Pro',
                          style: TextStyle(
                            color: AppColors.forest,
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your 3 free AI generation credits are used. Subscribe to keep creating.',
                    style: TextStyle(
                      color: AppColors.muted,
                      height: 1.5,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.ivory,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PRO · MONTHLY',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: .7,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text.rich(
                          TextSpan(
                            style: TextStyle(
                              color: AppColors.forest,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                            ),
                            children: [
                              TextSpan(text: '\$12'),
                              TextSpan(
                                text: ' / month',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),
                        _PlanBenefit(
                          icon: Icons.auto_awesome_outlined,
                          text: 'Continue creating while subscribed',
                        ),
                        SizedBox(height: 10),
                        _PlanBenefit(
                          icon: Icons.lock_outline,
                          text: 'Secure recurring checkout with Flutterwave',
                        ),
                      ],
                    ),
                  ),
                  if (_message != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _message!,
                      style: TextStyle(
                        color: _message!.startsWith('Checkout opened')
                            ? AppColors.muted
                            : AppColors.error,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _openingCheckout ? null : _openCheckout,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.forest,
                        foregroundColor: AppColors.ivory,
                        minimumSize: const Size(0, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _openingCheckout
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.ivory,
                              ),
                            )
                          : const Text('Continue to payment'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _checkingPayment ? null : _checkPayment,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.forest,
                        minimumSize: const Size(0, 48),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _checkingPayment
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('I’ve paid — check subscription'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanBenefit extends StatelessWidget {
  const _PlanBenefit({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.forest),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppColors.forest, fontSize: 13),
          ),
        ),
      ],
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
