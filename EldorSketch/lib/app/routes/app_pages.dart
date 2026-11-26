import 'package:get/get.dart';
import '../../features/auth/auth_page.dart';
import '../../features/projects/projects_page.dart';
import '../../features/settings/info_page.dart';
import '../../features/settings/styles_page.dart';
import '../../features/workspace/workspace_page.dart';

class AppRoutes {
  static const auth = '/auth';
  static const workspace = '/';
  static const projects = '/projects';
  static const styles = '/styles';
  static const info = '/info';
}

class AppPages {
  static final pages = <GetPage>[
    GetPage(name: AppRoutes.auth, page: () => const AuthPage()),
    GetPage(name: AppRoutes.workspace, page: () => const WorkspacePage()),
    GetPage(name: AppRoutes.projects, page: () => const ProjectsPage()),
    GetPage(name: AppRoutes.styles, page: () => const StylesPage()),
    GetPage(name: AppRoutes.info, page: () => const InfoPage()),
  ];
}
