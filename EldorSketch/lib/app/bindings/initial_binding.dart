import 'package:get/get.dart';
import '../../data/repositories/project_repository.dart';
import '../../data/services/design_service.dart';
import '../../data/services/eldor_api.dart';
import '../../features/create_design/create_design_controller.dart';
import '../../features/workspace/workspace_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final api = EldorApi();
    Get.put(api);
    Get.put<DesignService>(ApiDesignService(api));
    Get.put(ProjectRepository(Get.find<DesignService>()));
    Get.put(WorkspaceController());
    Get.put(CreateDesignController());
  }
}
