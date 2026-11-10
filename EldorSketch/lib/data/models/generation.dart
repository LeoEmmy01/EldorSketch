import 'dart:typed_data';
import 'scene_snapshot.dart';

class GenerationRequest {
  const GenerationRequest({
    required this.mode,
    required this.prompt,
    required this.roomType,
    required this.style,
    required this.mood,
    required this.budget,
    required this.furnishing,
    this.image,
  });
  final String mode, prompt, roomType, style, mood, budget, furnishing;
  final Uint8List? image;
}

class GenerationResult {
  const GenerationResult(
      {required this.scene, required this.isDemo, this.message, this.imageUrl});
  final SceneSnapshot scene;
  final bool isDemo;
  final String? message;
  final String? imageUrl;
}
