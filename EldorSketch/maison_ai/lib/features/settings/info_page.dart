import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/app_theme.dart';

class InfoPage extends StatelessWidget {
  const InfoPage({super.key});
  @override
  Widget build(BuildContext context) {
    final title = (Get.arguments as String?) ?? 'Settings';
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.ivory,
        scrolledUnderElevation: 0,
      ),
      body: Center(
        child: Text('$title will be available once accounts and the backend are connected.',
            textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
      ),
    );
  }
}
