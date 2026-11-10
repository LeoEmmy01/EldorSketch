import 'package:get/get.dart';
import '../../data/repositories/project_repository.dart';
import '../../data/services/design_service.dart';
import '../../features/create_design/create_design_controller.dart';
import '../../features/workspace/workspace_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Swap for ApiDesignService(Dio(BaseOptions(baseUrl: ...))) when FastAPI is ready.
    Get.put<DesignService>(MockDesignService());
    Get.put(ProjectRepository());
    Get.put(WorkspaceController());
    Get.put(CreateDesignController());
  }
}
