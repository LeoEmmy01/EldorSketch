import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/design_project.dart';
import '../../data/models/generation.dart';
import '../../data/models/scene_snapshot.dart';
import '../../data/repositories/project_repository.dart';
import '../../data/services/design_service.dart';

const regenKeys = ['wallFinish', 'sofaMaterial', 'decorStyle'];

class WorkspaceController extends GetxController {
  final ProjectRepository repo = Get.find();
  final DesignService service = Get.find();

  final project = Rxn<DesignProject>();
  final scene = SceneSnapshot.initial().obs; // live draft
  final applied = SceneSnapshot.initial().obs; // saved state
  final undoStack = <SceneSnapshot>[].obs;
  final redoStack = <SceneSnapshot>[].obs;
  final selected = RxnString();
  final selectedSwatch = 0.obs;
  final panelOpen = true.obs;
  final compare = false.obs;
  final generating = false.obs;
  final progress = 0.0.obs;
  final tc = TransformationController();

  bool get dirty => scene.value != applied.value;

  /// Options the demo scene cannot render; they need a real regeneration.
  List<String> get pendingRegen {
    final p = project.value;
    if (p == null) return const [];
    return regenKeys.where((k) => scene.value.options[k] != p.rendered.options[k]).toList();
  }

  @override
  void onInit() {
    super.onInit();
    if (repo.projects.isNotEmpty) open(repo.projects.first);
  }

  @override
  void onClose() {
    tc.dispose();
    super.onClose();
  }

  void open(DesignProject p) {
    project.value = p;
    scene.value = p.scene;
    applied.value = p.scene;
    undoStack.clear();
    redoStack.clear();
    selected.value = null;
    compare.value = false;
    fit();
  }

  void select(String? k) => selected.value = k;
  void togglePanel() => panelOpen.toggle();
  void toggleCompare() => compare.toggle();

  void setPaletteColor(int i, Color c) {
    final p = [...scene.value.palette];
    p[i] = c;
    scene.value = scene.value.copyWith(palette: p);
  }

  void setOption(String k, String v) =>
      scene.value = scene.value.copyWith(options: {...scene.value.options, k: v});

  void setWarmth(double v) => scene.value = scene.value.copyWith(warmth: v);

  void apply() {
    if (!dirty) return;
    undoStack.add(applied.value);
    redoStack.clear();
    applied.value = scene.value;
    project.value?.versions.add(scene.value);
    _persist();
  }

  void reset() => scene.value = applied.value;

  void undo() {
    if (undoStack.isEmpty) return;
    redoStack.add(applied.value);
    final s = undoStack.removeLast();
    applied.value = s;
    scene.value = s;
    _persist();
  }

  void redo() {
    if (redoStack.isEmpty) return;
    undoStack.add(applied.value);
    final s = redoStack.removeLast();
    applied.value = s;
    scene.value = s;
    _persist();
  }

  void _persist() {
    final p = project.value;
    if (p == null) return;
    p.scene = applied.value;
    repo.projects.refresh();
  }

  void zoom(double f) {
    final cur = tc.value.getMaxScaleOnAxis();
    final next = (cur * f).clamp(1.0, 4.0);
    final m = tc.value.clone()..scale(next / cur, next / cur, 1.0);
    tc.value = m;
  }

  void fit() => tc.value = Matrix4.identity();

  Future<void> generate(GenerationRequest req) async {
    generating.value = true;
    progress.value = 0;
    try {
      final res = await service.generate(req, onProgress: (v) => progress.value = v);
      final p = DesignProject(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: '${req.style} ${req.roomType}',
        createdAt: DateTime.now(),
        roomType: req.roomType,
        style: req.style,
        mood: req.mood,
        prompt: req.prompt,
        baseline: res.scene,
        scene: res.scene,
        originalImage: req.image,
        isDemo: res.isDemo,
      );
      repo.add(p);
      open(p);
    } finally {
      generating.value = false;
    }
  }

  Future<void> regenerate() async {
    final p = project.value;
    if (p == null) return;
    generating.value = true;
    try {
      final r = await service.regenerate(p, scene.value);
      p.rendered = scene.value;
      scene.refresh();
      Get.snackbar('Regeneration', r.message ?? 'Updated.',
          snackPosition: SnackPosition.BOTTOM, maxWidth: 420, margin: const EdgeInsets.all(16));
    } catch (e) {
      Get.snackbar('Regeneration failed', 'Please try again.',
          snackPosition: SnackPosition.BOTTOM, maxWidth: 420, margin: const EdgeInsets.all(16));
    } finally {
      generating.value = false;
    }
  }
}
