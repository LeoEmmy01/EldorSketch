import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/generation.dart';
import '../workspace/workspace_controller.dart';

const roomTypes = [
  'Living Room',
  'Bedroom',
  'Kitchen',
  'Office',
  'Bathroom',
  'Other',
];
const designStyles = [
  'Modern',
  'Scandinavian',
  'Japandi',
  'Boho',
  'Minimalist',
  'Industrial',
  'Luxury',
];
const moods = ['Calm', 'Warm', 'Bright', 'Elegant', 'Contemporary'];
const budgets = ['Any', 'Under \$5k', '\$5k to \$15k', '\$15k+'];
const furnishings = ['Keep existing', 'Replace some', 'Start fresh'];
const promptHint =
    'Describe your ideal room. For example, create a warm Japandi living room with natural oak furniture, soft ivory walls, linen upholstery and gentle ambient lighting.';
const promptSuggestions = <(String, String)>[
  (
    'Warm Japandi',
    'A warm Japandi living room with natural oak furniture, soft ivory walls, linen upholstery and gentle ambient lighting.',
  ),
  (
    'Bright Scandinavian',
    'A bright Scandinavian bedroom with pale ash flooring, white linen bedding and a single warm accent.',
  ),
  (
    'Elegant study',
    'An elegant home office in deep forest green with walnut details and warm brass lighting.',
  ),
];

class CreateDesignController extends GetxController {
  final ws = Get.find<WorkspaceController>();
  final mode = 'upload'.obs; // upload | describe | plan
  final imageBytes = Rxn<Uint8List>();
  final imageName = RxnString();
  final roomType = roomTypes.first.obs;
  final style = 'Japandi'.obs;
  final mood = 'Calm'.obs;
  final budget = budgets.first.obs;
  final furnishing = furnishings.first.obs;
  final error = RxnString();
  final prompt = TextEditingController();

  @override
  void onClose() {
    prompt.dispose();
    super.onClose();
  }

  Future<void> pickImage() async {
    final pickedFile = await FilePicker.pickFile(type: FileType.image);
    if (pickedFile == null) return;
    final bytes = await pickedFile.readAsBytes();
    setImage(bytes, pickedFile.name);
  }

  void setImage(Uint8List bytes, String name) {
    final ok = RegExp(
      r'\.(jpe?g|png|webp)$',
      caseSensitive: false,
    ).hasMatch(name);
    if (!ok) {
      error.value = 'Please choose a JPG, PNG or WebP image.';
      return;
    }
    if (bytes.lengthInBytes > 10 * 1024 * 1024) {
      error.value = 'That image is over 10 MB. Try a smaller one.';
      return;
    }
    error.value = null;
    imageBytes.value = bytes;
    imageName.value = name;
  }

  void removeImage() {
    imageBytes.value = null;
    imageName.value = null;
  }

  Future<void> submit() async {
    error.value = null;
    final text = prompt.text.trim();
    if (mode.value == 'plan') {
      error.value =
          'Floor plan uploads are coming soon. Choose Photo or Describe.';
      return;
    }
    if (mode.value == 'upload' && imageBytes.value == null && text.isEmpty) {
      error.value =
          'Add a room photo, or switch to Describe and write a short prompt.';
      return;
    }
    if (mode.value == 'describe' && text.isEmpty) {
      error.value = 'Write a short description of the room you want.';
      return;
    }
    try {
      await ws.generate(
        GenerationRequest(
          mode: mode.value,
          prompt: text,
          roomType: roomType.value,
          style: style.value,
          mood: mood.value,
          budget: budget.value,
          furnishing: furnishing.value,
          image: mode.value == 'upload' ? imageBytes.value : null,
        ),
      );
      Get.back();
    } catch (e) {
      error.value = 'We could not generate the design. Check your connection and try again.';
    }
  }
}
