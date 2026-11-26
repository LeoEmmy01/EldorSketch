import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/routes/app_pages.dart';
import '../../app/theme/app_theme.dart';
import '../../core/responsive/responsive.dart';
import '../../core/widgets/app_widgets.dart';
import '../comparison/before_after.dart';
import '../create_design/create_design_panel.dart';
import '../customization/customize_panel.dart';
import '../export/export_dialogs.dart';
import '../palette/palette_panel.dart';
import 'app_drawer.dart';
import 'scene_view.dart';
import 'workspace_controller.dart';

void showCustomizeSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.ivory,
    builder: (_) => ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .75),
      child: const SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
            children: [PalettePanel(), Divider(height: 32), CustomizePanel()]),
      ),
    ),
  );
}

class WorkspacePage extends StatelessWidget {
  const WorkspacePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<WorkspaceController>();
    return Scaffold(
      drawer: const AppDrawer(),
      body: SafeArea(
        child: ResponsiveBuilder(builder: (context, size, cons) {
          final mobile = size == ScreenSize.mobile;
          return Obx(() {
            final has = c.project.value != null;
            final canvas = Stack(children: [
              Positioned.fill(
                  child:
                      has ? CanvasArea(mobile: mobile) : const _EmptyState()),
              const Positioned(top: 12, left: 12, right: 12, child: TopBar()),
              if (has)
                Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Center(child: CanvasToolbar(mobile: mobile))),
            ]);
            if (mobile) {
              return Column(children: [
                Expanded(child: canvas),
                if (has)
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                    decoration: const BoxDecoration(
                        color: Colors.white,
                        border:
                            Border(top: BorderSide(color: AppColors.border))),
                    child: const PalettePanel(compact: true),
                  ),
              ]);
            }
            final panelW = size == ScreenSize.desktop ? 340.0 : 300.0;
            return Row(children: [
              Expanded(child: canvas),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: has && c.panelOpen.value ? panelW : 0,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.centerLeft,
                    minWidth: panelW,
                    maxWidth: panelW,
                    child: Container(
                      decoration: const BoxDecoration(
                          color: Colors.white,
                          border: Border(
                              left: BorderSide(color: AppColors.border))),
                      child: const SingleChildScrollView(
                        padding: EdgeInsets.all(20),
                        child: Column(children: [
                          PalettePanel(),
                          Divider(height: 32),
                          CustomizePanel()
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            ]);
          });
        }),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Start your first room',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('Upload a room photo to create a design.',
              style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 16),
          TintedButton(
              label: 'Create Design',
              icon: Icons.add,
              primary: true,
              onPressed: () => showCreateDesign(context)),
        ]),
      );
}

class TopBar extends StatelessWidget {
  const TopBar({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Get.find<WorkspaceController>();
    return LayoutBuilder(builder: (ctx, cons) {
      final compact = cons.maxWidth < 640;
      return Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.ivory.withAlpha(238),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          IconButton(
              tooltip: 'Menu',
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(ctx).openDrawer()),
          Logo(showName: cons.maxWidth > 420),
          const SizedBox(width: 12),
          Expanded(
            child: Obx(() => Text(c.project.value?.name ?? '',
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontSize: 13))),
          ),
          if (compact)
            IconButton.filledTonal(
                tooltip: 'Create Design',
                style: IconButton.styleFrom(
                    backgroundColor: AppColors.forest,
                    foregroundColor: AppColors.ivory),
                onPressed: () => showCreateDesign(ctx),
                icon: const Icon(Icons.add))
          else
            TintedButton(
                label: 'Create Design',
                icon: Icons.add,
                primary: true,
                onPressed: () => showCreateDesign(ctx)),
          Obx(() => c.project.value == null
              ? const SizedBox.shrink()
              : Row(mainAxisSize: MainAxisSize.min, children: [
                  const SizedBox(width: 6),
                  if (compact) ...[
                    IconButton(
                        tooltip: 'Export',
                        onPressed: () => showExportDialog(ctx),
                        icon: const Icon(Icons.file_download_outlined)),
                    IconButton(
                        tooltip: 'Share',
                        onPressed: () => showShareDialog(ctx),
                        icon: const Icon(Icons.ios_share)),
                  ] else ...[
                    TintedButton(
                        label: 'Export',
                        icon: Icons.file_download_outlined,
                        onPressed: () => showExportDialog(ctx)),
                    const SizedBox(width: 6),
                    TintedButton(
                        label: 'Share',
                        icon: Icons.ios_share,
                        onPressed: () => showShareDialog(ctx)),
                  ],
                ])),
          IconButton(
              tooltip: 'Account',
              icon: const Icon(Icons.account_circle_outlined),
              onPressed: () =>
                  Get.toNamed(AppRoutes.info, arguments: 'Account')),
        ]),
      );
    });
  }
}

class CanvasArea extends StatelessWidget {
  const CanvasArea({super.key, required this.mobile});
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<WorkspaceController>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 80, 16, 76),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: Obx(() {
              final p = c.project.value!;
              final s = c.scene.value;
              final Widget before = p.originalImage != null
                  ? ColoredBox(
                      color: AppColors.ivory,
                      child:
                          Image.memory(p.originalImage!, fit: BoxFit.contain))
                  : SceneView(snapshot: p.baseline);
              final Widget after = p.renderedImage != null
                  ? ColoredBox(
                      color: AppColors.ivory,
                      child:
                          Image.memory(p.renderedImage!, fit: BoxFit.contain))
                  : SceneView(snapshot: s);
              return DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withAlpha(14),
                        blurRadius: 24,
                        offset: const Offset(0, 8))
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(fit: StackFit.expand, children: [
                    c.compare.value
                        ? BeforeAfter(before: before, after: after)
                        : InteractiveViewer(
                            transformationController: c.tc,
                            minScale: 1,
                            maxScale: 4,
                            child: p.renderedImage != null
                                ? ColoredBox(
                                    color: AppColors.ivory,
                                    child: Image.memory(p.renderedImage!,
                                        fit: BoxFit.contain))
                                : SceneView(
                                    snapshot: s,
                                    selected: c.selected.value,
                                    onSelect: (k) {
                                      c.select(k);
                                      if (k != null && mobile) {
                                        showCustomizeSheet(context);
                                      }
                                    },
                                  ),
                          ),
                    if (p.isDemo)
                      Positioned(
                        left: 12,
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                              color: AppColors.ivory.withAlpha(235),
                              borderRadius: BorderRadius.circular(20)),
                          child: const Text('Demo scene, not an AI render',
                              style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    if (c.generating.value)
                      Container(
                          color: AppColors.ivory.withAlpha(200),
                          child: const Center(
                              child: CircularProgressIndicator(
                                  color: AppColors.forest))),
                  ]),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class CanvasToolbar extends StatelessWidget {
  const CanvasToolbar({super.key, required this.mobile});
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<WorkspaceController>();
    Widget btn(IconData i, String tip, VoidCallback? f,
            {bool active = false}) =>
        IconButton(
          tooltip: tip,
          onPressed: f,
          icon: Icon(i, size: 20),
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          style: IconButton.styleFrom(
              backgroundColor: active ? AppColors.sage : Colors.transparent,
              foregroundColor: AppColors.forest),
        );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Obx(() => Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withAlpha(16),
                    blurRadius: 14,
                    offset: const Offset(0, 4))
              ],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              btn(Icons.undo, 'Undo', c.undoStack.isEmpty ? null : c.undo),
              btn(Icons.redo, 'Redo', c.redoStack.isEmpty ? null : c.redo),
              const SizedBox(height: 24, child: VerticalDivider(width: 10)),
              btn(Icons.remove, 'Zoom out', () => c.zoom(1 / 1.25)),
              btn(Icons.add, 'Zoom in', () => c.zoom(1.25)),
              btn(Icons.fit_screen_outlined, 'Fit to screen', c.fit),
              const SizedBox(height: 24, child: VerticalDivider(width: 10)),
              btn(Icons.compare, 'Before / after', c.toggleCompare,
                  active: c.compare.value),
              btn(Icons.tune, 'Customize',
                  mobile ? () => showCustomizeSheet(context) : c.togglePanel,
                  active: !mobile && c.panelOpen.value),
            ]),
          )),
    );
  }
}
