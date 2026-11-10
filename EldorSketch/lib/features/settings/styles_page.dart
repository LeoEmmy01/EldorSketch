import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/app_theme.dart';
import '../../data/services/design_service.dart';
import '../create_design/create_design_controller.dart';
import '../create_design/create_design_panel.dart';

class StylesPage extends StatelessWidget {
  const StylesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Design Styles', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.ivory,
        scrolledUnderElevation: 0,
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(20),
        crossAxisCount: MediaQuery.of(context).size.width > 700 ? 4 : 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.3,
        children: [
          for (final s in designStyles)
            Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: AppColors.border)),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Get.find<CreateDesignController>().style.value = s;
                  Get.back();
                  showCreateDesign(Get.context!);
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          for (final c in MockDesignService.sceneForStyle(s).palette)
                            Container(
                                width: 26,
                                height: 26,
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.border))),
                        ]),
                        Text(s, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      ]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
