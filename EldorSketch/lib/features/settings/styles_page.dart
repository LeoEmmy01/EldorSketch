import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/app_theme.dart';
import '../../data/services/eldor_api.dart';
import '../../data/services/design_service.dart';
import '../create_design/create_design_controller.dart';
import '../create_design/create_design_panel.dart';

class StylesPage extends StatelessWidget {
  const StylesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Design Styles',
            style: TextStyle(fontWeight: FontWeight.w700)),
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
          for (final s in designStyles) _StyleCard(style: s),
        ],
      ),
    );
  }
}

class _StyleCard extends StatefulWidget {
  const _StyleCard({required this.style});

  final String style;

  @override
  State<_StyleCard> createState() => _StyleCardState();
}

class _StyleCardState extends State<_StyleCard> {
  late Future<Uint8List> _preview;

  @override
  void initState() {
    super.initState();
    _preview = Get.find<EldorApi>().getStylePreview(widget.style);
  }

  void _retryPreview() {
    setState(() {
      _preview = Get.find<EldorApi>().getStylePreview(widget.style);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Get.find<CreateDesignController>().style.value = widget.style;
          Get.back();
          showCreateDesign(Get.context!);
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            FutureBuilder<Uint8List>(
              future: _preview,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Image.memory(snapshot.data!, fit: BoxFit.cover);
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.image_not_supported_outlined),
                          const SizedBox(height: 6),
                          Text(
                            apiErrorMessage(snapshot.error!),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 11),
                          ),
                          TextButton.icon(
                            onPressed: _retryPreview,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Row(children: [
                for (final color
                    in MockDesignService.sceneForStyle(widget.style).palette)
                  Container(
                    width: 24,
                    height: 24,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
              ]),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 24, 14, 12),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC000000)],
                  ),
                ),
                child: Text(
                  widget.style,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
