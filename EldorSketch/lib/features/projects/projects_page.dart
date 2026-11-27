import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/app_theme.dart';
import '../../data/models/design_project.dart';
import '../../data/repositories/project_repository.dart';
import '../export/export_dialogs.dart';
import '../workspace/scene_view.dart';
import '../workspace/workspace_controller.dart';

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final repo = Get.find<ProjectRepository>();
    final title = (Get.arguments as String?) ?? 'My Projects';
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.ivory,
        scrolledUnderElevation: 0,
      ),
      body: Obx(() {
        if (repo.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = [...repo.projects]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        if (list.isEmpty) return const Center(child: Text('No projects yet.'));
        return GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 340,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.2),
          itemCount: list.length,
          itemBuilder: (_, i) => _ProjectCard(list[i]),
        );
      }),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard(this.p);
  final DesignProject p;

  Future<void> _rename(BuildContext context) async {
    final repo = Get.find<ProjectRepository>();
    final ctl = TextEditingController(text: p.name);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename project'),
        content: TextField(controller: ctl, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () {
                if (ctl.text.trim().isNotEmpty) repo.rename(p, ctl.text.trim());
                Navigator.of(ctx).pop();
              },
              child: const Text('Save')),
        ],
      ),
    );
    ctl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = Get.find<ProjectRepository>();
    final ws = Get.find<WorkspaceController>();
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          ws.open(p);
          Get.back();
        },
        child: Column(children: [
          Expanded(
            child: SizedBox(
              width: double.infinity,
              child: ClipRect(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                      width: 320,
                      height: 200,
                      child: IgnorePointer(
                        child: p.renderedImage != null
                            ? Image.memory(p.renderedImage!, fit: BoxFit.cover)
                            : p.originalImage == null
                                ? SceneView(snapshot: p.scene)
                                : Image.memory(p.originalImage!,
                                    fit: BoxFit.cover),
                      )),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('${p.style} · ${p.roomType}',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.muted)),
                    ]),
              ),
              if (repo.supportsLocalProjectActions)
                PopupMenuButton<String>(
                  tooltip: 'More',
                  onSelected: (v) {
                    switch (v) {
                      case 'rename':
                        _rename(context);
                      case 'duplicate':
                        repo.duplicate(p);
                      case 'export':
                        showExportDialog(context);
                      case 'delete':
                        if (ws.project.value?.id == p.id) {
                          ws.project.value = null;
                        }
                        repo.remove(p);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                    PopupMenuItem(value: 'export', child: Text('Export')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}
