import 'package:get/get.dart';
import '../models/design_project.dart';
import '../services/design_service.dart';

/// In-memory store for the prototype. Replace internals with local DB / API.
class ProjectRepository {
  final projects = <DesignProject>[].obs;

  ProjectRepository() {
    _seed('Oak & Ivory Living', 'Living Room', 'Japandi', 'Calm', 3);
    _seed('Quiet Bedroom', 'Bedroom', 'Scandinavian', 'Bright', 6);
    _seed('Forest Study', 'Office', 'Luxury', 'Elegant', 10);
  }

  void _seed(String name, String room, String style, String mood, int daysAgo) {
    final s = MockDesignService.sceneForStyle(style);
    projects.add(DesignProject(
      id: 'seed-${projects.length}',
      name: name,
      createdAt: DateTime.now().subtract(Duration(days: daysAgo)),
      roomType: room,
      style: style,
      mood: mood,
      prompt: 'Sample project',
      baseline: s,
      scene: s,
    ));
  }

  void add(DesignProject p) => projects.insert(0, p);
  void duplicate(DesignProject p) => projects.insert(0, p.duplicate());
  void remove(DesignProject p) => projects.remove(p);
  void rename(DesignProject p, String name) {
    p.name = name;
    projects.refresh();
  }
}
