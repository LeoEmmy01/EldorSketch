import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/design_project.dart';
import '../models/generation.dart';
import '../models/scene_snapshot.dart';

abstract class DesignService {
  Future<GenerationResult> generate(GenerationRequest r, {void Function(double)? onProgress});
  Future<GenerationResult> regenerate(DesignProject p, SceneSnapshot target);
}

/// DEMO ONLY. Returns a style-based sample scene. Never an AI result.
class MockDesignService implements DesignService {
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
    const floors = {'Industrial': 'Concrete', 'Luxury': 'Walnut', 'Scandinavian': 'Pale ash'};
    final c = m[style] ?? m['Japandi']!;
    return SceneSnapshot(
      palette: c.map(Color.new).toList(),
      options: {...SceneSnapshot.defaultOptions, 'floor': floors[style] ?? 'Oak'},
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
  Future<GenerationResult> regenerate(DesignProject p, SceneSnapshot target) async {
    await Future.delayed(const Duration(milliseconds: 900));
    return GenerationResult(
        scene: target,
        isDemo: true,
        message: 'Demo service: no new render was produced. A live backend would regenerate here.');
  }
}

/// Live FastAPI client. Endpoint shapes are placeholders to align with the backend.
class ApiDesignService implements DesignService {
  ApiDesignService(this._dio);
  final Dio _dio;

  @override
  Future<GenerationResult> generate(GenerationRequest r,
      {void Function(double)? onProgress}) async {
    final form = FormData.fromMap({
      'prompt': r.prompt,
      'room_type': r.roomType,
      'style': r.style,
      'mood': r.mood,
      'budget': r.budget,
      'furnishing': r.furnishing,
      if (r.image != null) 'image': MultipartFile.fromBytes(r.image!, filename: 'room.jpg'),
    });
    final res = await _dio.post('/api/v1/designs/generate', data: form,
        onSendProgress: (s, t) {
      if (t > 0) onProgress?.call(s / t * 0.5);
    });
    final data = res.data as Map<String, dynamic>;
    return GenerationResult(
      scene: SceneSnapshot(
        palette: (data['palette'] as List).map((h) => hexToColor(h as String)).toList(),
        options: Map<String, String>.from(data['options'] ?? SceneSnapshot.defaultOptions),
        warmth: ((data['warmth'] ?? 0.5) as num).toDouble(),
      ),
      isDemo: false,
      imageUrl: data['image_url'] as String?,
    );
  }

  @override
  Future<GenerationResult> regenerate(DesignProject p, SceneSnapshot target) async {
    final res = await _dio.post('/api/v1/designs/${p.id}/regenerate', data: {
      'palette': target.palette.map(hexOf).toList(),
      'options': target.options,
      'warmth': target.warmth,
    });
    return GenerationResult(
        scene: target, isDemo: false, imageUrl: (res.data as Map)['image_url'] as String?);
  }
}
