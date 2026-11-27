import 'package:flutter/material.dart';
import '../models/design_project.dart';
import '../models/generation.dart';
import '../models/scene_snapshot.dart';
import 'eldor_api.dart';

abstract class DesignService {
  Future<GenerationResult> generate(GenerationRequest r,
      {void Function(double)? onProgress});
  Future<GenerationResult> regenerate(DesignProject p, SceneSnapshot target,
      {void Function(double)? onProgress});
  Future<List<DesignProject>> listProjects();
  Future<void> updatePalette(DesignProject p, SceneSnapshot target);
  bool get supportsLocalProjectActions;
  bool get supportsRegeneration;
}

/// DEMO ONLY. Returns a style-based sample scene. Never an AI result.
class MockDesignService implements DesignService {
  @override
  bool get supportsLocalProjectActions => true;

  @override
  bool get supportsRegeneration => true;

  static SceneSnapshot sceneForStyle(String style) {
    const m = <String, List<int>>{
      'Modern': [0xFFE9E6DF, 0xFF4A5560, 0xFFC96F4A],
      'Scandinavian': [0xFFF3F1EC, 0xFFB9C4C9, 0xFFD9A441],
      'Japandi': [0xFFEDE6D8, 0xFF8A7A62, 0xFF2F4A3A],
      'Boho': [0xFFF1E4D2, 0xFFB5694A, 0xFF3F7F78],
      'Minimalist': [0xFFF4F4F1, 0xFFCFCFC8, 0xFF172719],
      'Industrial': [0xFFC9C6C0, 0xFF3E3F42, 0xFFB5532F],
      'Luxury': [0xFFE8E1D3, 0xFF1F3A2C, 0xFFC2A25D],
    };
    const floors = {
      'Industrial': 'Concrete',
      'Luxury': 'Walnut',
      'Scandinavian': 'Pale ash'
    };
    final c = m[style] ?? m['Japandi']!;
    return SceneSnapshot(
      palette: c.map(Color.new).toList(),
      options: {
        ...SceneSnapshot.defaultOptions,
        'floor': floors[style] ?? 'Oak'
      },
      warmth: style == 'Industrial' ? 0.3 : 0.55,
    );
  }

  @override
  Future<GenerationResult> generate(GenerationRequest r,
      {void Function(double)? onProgress}) async {
    for (var i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 180));
      onProgress?.call(i / 10);
    }
    return GenerationResult(
        scene: sceneForStyle(r.style),
        isDemo: true,
        message: 'Demo scene. Connect the backend for real renders.');
  }

  @override
  Future<GenerationResult> regenerate(DesignProject p, SceneSnapshot target,
      {void Function(double)? onProgress}) async {
    await Future.delayed(const Duration(milliseconds: 900));
    onProgress?.call(1);
    return GenerationResult(
        scene: target,
        isDemo: true,
        message:
            'Demo service: no new render was produced. A live backend would regenerate here.');
  }

  @override
  Future<List<DesignProject>> listProjects() async => [];

  @override
  Future<void> updatePalette(DesignProject p, SceneSnapshot target) async {}
}

/// Live client for the documented EldorSketch FastAPI API.
class ApiDesignService implements DesignService {
  @override
  bool get supportsLocalProjectActions => false;

  @override
  bool get supportsRegeneration => true;

  ApiDesignService(this._api);
  final EldorApi _api;

  @override
  Future<GenerationResult> generate(GenerationRequest r,
          {void Function(double)? onProgress}) =>
      _api.generate(r, onProgress: onProgress);

  @override
  Future<GenerationResult> regenerate(DesignProject p, SceneSnapshot target,
          {void Function(double)? onProgress}) =>
      _api.regenerate(p, target, onProgress: onProgress);

  @override
  Future<List<DesignProject>> listProjects() => _api.listProjects();

  @override
  Future<void> updatePalette(DesignProject p, SceneSnapshot target) =>
      _api.updatePalette(p, target);
}
