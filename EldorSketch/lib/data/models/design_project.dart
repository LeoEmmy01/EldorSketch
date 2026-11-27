import 'dart:typed_data';
import 'scene_snapshot.dart';

class DesignProject {
  DesignProject({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.roomType,
    required this.style,
    required this.mood,
    required this.prompt,
    required this.baseline,
    required this.scene,
    this.originalImage,
    this.renderedImage,
    this.imageUrl,
    this.isDemo = true,
    List<SceneSnapshot>? versions,
  })  : rendered = scene,
        versions = versions ?? [scene];

  final String id;
  String name;
  final DateTime createdAt;
  final String roomType, style, mood, prompt;
  final Uint8List? originalImage;
  Uint8List? renderedImage;
  String? imageUrl;
  final SceneSnapshot baseline; // first generated version, used by Before/After
  SceneSnapshot scene; // saved, applied state (includes the 3-color palette)
  SceneSnapshot rendered; // what the last render actually reflects
  final List<SceneSnapshot> versions;
  final bool isDemo;

  DesignProject duplicate() => DesignProject(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: '$name copy',
        createdAt: DateTime.now(),
        roomType: roomType,
        style: style,
        mood: mood,
        prompt: prompt,
        baseline: baseline,
        scene: scene,
        originalImage: originalImage,
        renderedImage: renderedImage,
        imageUrl: imageUrl,
        isDemo: isDemo,
        versions: List.of(versions),
      );
}
