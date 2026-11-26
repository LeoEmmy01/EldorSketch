import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/theme/app_theme.dart';

void main() => runApp(const EldorSketch());

class EldorSketch extends StatelessWidget {
  const EldorSketch({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'EldorSketch',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.auth,
      getPages: AppPages.pages,
    );
  }
}
