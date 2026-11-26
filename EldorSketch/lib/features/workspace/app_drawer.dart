import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/routes/app_pages.dart';
import '../../app/theme/app_theme.dart';
import '../../data/repositories/project_repository.dart';
import '../../data/services/eldor_api.dart';
import 'workspace_controller.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final items = <(IconData, String, String, Object?)>[
      (Icons.folder_outlined, 'My Projects', AppRoutes.projects, 'My Projects'),
      (Icons.palette_outlined, 'Explore Design Styles', AppRoutes.styles, null),
      (
        Icons.bookmark_border,
        'Saved Designs',
        AppRoutes.projects,
        'Saved Designs'
      ),
      (Icons.history, 'Design History', AppRoutes.projects, 'Design History'),
      (Icons.settings_outlined, 'Settings', AppRoutes.info, 'Settings'),
      (
        Icons.help_outline,
        'Help and Support',
        AppRoutes.info,
        'Help and Support'
      ),
      (Icons.person_outline, 'Account', AppRoutes.info, 'Account'),
    ];
    return Drawer(
      width: w < 640 ? w * .86 : 320,
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 12), child: Logo()),
          const Divider(),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final i in items)
                  ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    leading: Icon(i.$1, color: AppColors.forest),
                    title: Text(i.$2,
                        style: const TextStyle(fontWeight: FontWeight.w500)),
                    onTap: () {
                      Navigator.of(context).pop();
                      Get.toNamed(i.$3, arguments: i.$4);
                    },
                  ),
              ],
            ),
          ),
          ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            leading: const Icon(Icons.logout, color: AppColors.forest),
            title: const Text('Sign out'),
            onTap: () async {
              Navigator.of(context).pop();
              await Get.find<EldorApi>().logout();
              Get.find<ProjectRepository>().projects.clear();
              Get.find<WorkspaceController>().project.value = null;
              Get.offAllNamed(AppRoutes.auth);
            },
          ),
        ]),
      ),
    );
  }
}

class Logo extends StatelessWidget {
  const Logo({super.key, this.showName = true});
  final bool showName;
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
              color: AppColors.forest, borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.weekend_outlined,
              size: 16, color: AppColors.ivory),
        ),
        if (showName) ...[
          const SizedBox(width: 8),
          const Text('EldorSketch',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        ],
      ]);
}
