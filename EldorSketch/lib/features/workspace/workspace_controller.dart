import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/design_project.dart';
import '../../data/models/generation.dart';
import '../../data/models/scene_snapshot.dart';
import '../../data/repositories/project_repository.dart';
import '../../data/services/design_service.dart';
import '../../data/services/eldor_api.dart';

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
    if (p == null || !service.supportsRegeneration) return const [];
    return regenKeys
        .where((k) => scene.value.options[k] != p.rendered.options[k])
        .toList();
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

  void setOption(String k, String v) => scene.value =
      scene.value.copyWith(options: {...scene.value.options, k: v});

  void setWarmth(double v) => scene.value = scene.value.copyWith(warmth: v);

  Future<void> apply() async {
    if (!dirty) return;
    final p = project.value;
    try {
      if (p != null && service.supportsRegeneration) {
        generating.value = true;
        progress.value = 0;
        progress.value = 0;
        final result = await service.regenerate(
          p,
          scene.value,
          onProgress: (value) => progress.value = value,
        );
        if (result.renderedImage != null) {
          p.renderedImage = result.renderedImage;
          p.imageUrl = result.imageUrl;
        }
        p.rendered = scene.value;
        scene.refresh();
      } else if (p != null) {
        await service.updatePalette(p, scene.value);
      }
    } on PaymentRequiredException {
      rethrow;
    } catch (e) {
      Get.snackbar('Could not apply changes', apiErrorMessage(e),
          snackPosition: SnackPosition.BOTTOM,
          maxWidth: 420,
          margin: const EdgeInsets.all(16));
      return;
    } finally {
      generating.value = false;
    }
    undoStack.add(applied.value);
    redoStack.clear();
    applied.value = scene.value;
    project.value?.versions.add(scene.value);
    _persist();
    if (p != null && !p.isDemo) {
      Get.snackbar(
        'Design updated',
        'The current design was regenerated with your new palette.',
        snackPosition: SnackPosition.BOTTOM,
        maxWidth: 420,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  void reset() => scene.value = applied.value;

  Future<void> undo() async {
    if (undoStack.isEmpty) return;
    final s = undoStack.removeLast();
    final p = project.value;
    if (p != null) {
      try {
        await service.updatePalette(p, s);
      } catch (e) {
        undoStack.add(s);
        Get.snackbar('Could not save changes', apiErrorMessage(e),
            snackPosition: SnackPosition.BOTTOM,
            maxWidth: 420,
            margin: const EdgeInsets.all(16));
        return;
      }
    }
    redoStack.add(applied.value);
    applied.value = s;
    scene.value = s;
    _persist();
  }

  Future<void> redo() async {
    if (redoStack.isEmpty) return;
    final s = redoStack.removeLast();
    final p = project.value;
    if (p != null) {
      try {
        await service.updatePalette(p, s);
      } catch (e) {
        redoStack.add(s);
        Get.snackbar('Could not save changes', apiErrorMessage(e),
            snackPosition: SnackPosition.BOTTOM,
            maxWidth: 420,
            margin: const EdgeInsets.all(16));
        return;
      }
    }
    undoStack.add(applied.value);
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
      final res =
          await service.generate(req, onProgress: (v) => progress.value = v);
      final p = DesignProject(
        id: res.projectId ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: res.projectName ?? '${req.style} ${req.roomType}',
        createdAt: DateTime.now(),
        roomType: req.roomType,
        style: req.style,
        mood: req.mood,
        prompt: res.projectPrompt ?? req.prompt,
        baseline: res.scene,
        scene: res.scene,
        originalImage: res.originalImage ?? req.image,
        renderedImage: res.renderedImage,
        imageUrl: res.imageUrl,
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
      final r = await service.regenerate(
        p,
        scene.value,
        onProgress: (value) => progress.value = value,
      );
      if (r.renderedImage != null) {
        p.renderedImage = r.renderedImage;
        p.imageUrl = r.imageUrl;
      }
      p.rendered = scene.value;
      scene.refresh();
      Get.snackbar('Regeneration', r.message ?? 'Updated.',
          snackPosition: SnackPosition.BOTTOM,
          maxWidth: 420,
          margin: const EdgeInsets.all(16));
    } catch (e) {
      Get.snackbar('Regeneration unavailable', apiErrorMessage(e),
          snackPosition: SnackPosition.BOTTOM,
          maxWidth: 420,
          margin: const EdgeInsets.all(16));
    } finally {
      generating.value = false;
    }
  }
}
