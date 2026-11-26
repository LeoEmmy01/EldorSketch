import 'package:get/get.dart';
import '../models/design_project.dart';
import '../services/design_service.dart';

class ProjectRepository {
  ProjectRepository(this._service);

  final DesignService _service;
  final projects = <DesignProject>[].obs;
  final loading = false.obs;

  bool get supportsLocalProjectActions => _service.supportsLocalProjectActions;

  Future<void> load() async {
    loading.value = true;
    try {
      projects.assignAll(await _service.listProjects());
    } finally {
      loading.value = false;
    }
  }

  void add(DesignProject p) => projects.insert(0, p);
  void duplicate(DesignProject p) => projects.insert(0, p.duplicate());
  void remove(DesignProject p) => projects.remove(p);
  void rename(DesignProject p, String name) {
    p.name = name;
    projects.refresh();
  }
}
