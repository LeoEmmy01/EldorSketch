import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/design_project.dart';
import '../models/generation.dart';
import '../models/scene_snapshot.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class PaymentRequiredException extends ApiException {
  const PaymentRequiredException(super.message);
}

class EldorApi {
  EldorApi({
    Dio? dio,
    FlutterSecureStorage? storage,
  })  : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: const String.fromEnvironment(
                'ELDOR_API_URL',
                defaultValue: 'https://eldor-fastapi.onrender.com',
              ),
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(minutes: 2),
            )),
        _storage = storage ?? const FlutterSecureStorage() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = _accessToken;
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ));
  }

  final Dio _dio;
  final FlutterSecureStorage _storage;
  String? _accessToken;

  bool get hasSession => _accessToken != null;

  Future<void> restoreSession() async {
    _accessToken = await _storage.read(key: 'eldor_access_token');
  }

  Future<void> register(
    String email,
    String password, {
    String? username,
  }) async {
    await _dio.post<void>(
      '/api/v1/auth/register',
      data: {
        'email': email,
        'password': password,
        if (username != null && username.trim().isNotEmpty)
          'username': username.trim(),
      },
    );
  }

  Future<void> login(String email, String password) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/login',
      data: {'email': email, 'password': password},
    );
    final token = response.data?['access_token'] as String?;
    if (token == null || token.isEmpty) {
      throw const ApiException('The server did not return an access token.');
    }
    await _storage.write(key: 'eldor_access_token', value: token);
    _accessToken = token;
  }

  Future<void> logout() async {
    _accessToken = null;
    await _storage.delete(key: 'eldor_access_token');
  }

  Future<void> recoverPassword(String email) async {
    await _dio.post<void>(
      '/api/v1/auth/recover-password',
      data: {'email': email},
    );
  }

  Future<void> resetPassword(
      String email, String token, String newPassword) async {
    await _dio.post<void>(
      '/api/v1/auth/reset-password',
      data: {
        'email': email,
        'token': token,
        'new_password': newPassword,
      },
    );
  }

  Future<Uri> createUpgradeCheckout() async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/payments/flutterwave/checkout',
      );
      final checkoutUrl = response.data?['checkout_url'] as String?;
      final uri = checkoutUrl == null ? null : Uri.tryParse(checkoutUrl);
      if (uri == null ||
          uri.scheme != 'https' ||
          uri.host != 'checkout.flutterwave.com') {
        throw const ApiException(
          'The server returned an invalid Flutterwave checkout link.',
        );
      }
      return uri;
    } on DioException catch (error) {
      throw ApiException(apiErrorMessage(error));
    }
  }

  Future<bool> hasActiveSubscription() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/payments/status',
      );
      final isPaid = response.data?['is_paid'];
      if (isPaid is! bool) {
        throw const ApiException(
          'The server returned an invalid subscription status.',
        );
      }
      return isPaid;
    } on DioException catch (error) {
      throw ApiException(apiErrorMessage(error));
    }
  }

  Future<Uint8List> getStylePreview(String style) async {
    try {
      final response = await _dio.get<List<int>>(
        '/api/v1/style-previews/${Uri.encodeComponent(style.toLowerCase())}',
        queryParameters: const {'size': 'thumbnail'},
        options: Options(responseType: ResponseType.bytes),
      );
      final data = response.data;
      if (data == null || data.isEmpty) {
        throw const ApiException('The style preview returned no image.');
      }
      return Uint8List.fromList(data);
    } on DioException catch (error) {
      throw ApiException(apiErrorMessage(error));
    }
  }

  Future<List<DesignProject>> listProjects() async {
    final response = await _dio.get<List<dynamic>>('/api/v1/projects');
    final projects = <DesignProject>[];
    for (final item in response.data ?? const []) {
      if (item is! Map<String, dynamic>) {
        throw const ApiException('The server returned an invalid project.');
      }
      final project = await _projectFromJson(item);
      projects.add(project);
    }
    return projects;
  }

  Future<void> updatePalette(DesignProject project, SceneSnapshot scene) async {
    await _dio.patch<void>(
      '/api/v1/projects/${Uri.encodeComponent(project.id)}/palette',
      data: {
        'primary_color': hexOf(scene.palette[0]),
        'secondary_color': hexOf(scene.palette[1]),
        'accent_color': hexOf(scene.palette[2]),
      },
    );
  }

  Future<GenerationResult> regenerate(
    DesignProject project,
    SceneSnapshot target, {
    void Function(double)? onProgress,
  }) async {
    final basePrompt = project.prompt.trim().isEmpty
        ? 'Redesign the ${project.roomType} in ${project.style} style.'
        : project.prompt.trim();
    try {
      final queued = await _dio.post<Map<String, dynamic>>(
        '/api/v2/generations',
        data: {
          'project_id': project.id,
          'prompt': basePrompt,
          'use_latest_image': true,
          'palette': {
            'primary_color': hexOf(target.palette[0]),
            'secondary_color': hexOf(target.palette[1]),
            'accent_color': hexOf(target.palette[2]),
          },
        },
      );
      final jobId = queued.data?['job_id'] as String?;
      if (jobId == null || jobId.isEmpty) {
        throw const ApiException('The server did not return a generation job.');
      }

      final outputUrl = await _waitForGeneration(jobId, onProgress);
      final image = await _downloadBytes(outputUrl);
      onProgress?.call(1);
      return GenerationResult(
        scene: target,
        isDemo: false,
        imageUrl: outputUrl,
        projectPrompt: basePrompt,
        projectId: project.id,
        projectName: project.name,
        renderedImage: image,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 402) {
        throw PaymentRequiredException(apiErrorMessage(error));
      }
      throw ApiException(apiErrorMessage(error));
    }
  }

  Future<GenerationResult> generate(GenerationRequest request,
      {void Function(double)? onProgress}) async {
    try {
      final accessResponse = await _dio.get<Map<String, dynamic>>(
        '/api/v2/generations/access',
      );
      final allowed = accessResponse.data?['allowed'];
      if (allowed is! bool) {
        throw const ApiException(
          'The server returned an invalid generation-access status.',
        );
      }
      if (!allowed) {
        throw const PaymentRequiredException(
          'Your free designs are used. Upgrade to keep creating.',
        );
      }

      final image = request.image;
      String? filename;
      if (image != null) {
        final upload = await _dio.post<Map<String, dynamic>>(
          '/api/v1/upload',
          data: FormData.fromMap({
            'file': MultipartFile.fromBytes(
              image,
              filename: _safeImageName(request.imageName),
            ),
          }),
          onSendProgress: (sent, total) {
            if (total > 0) onProgress?.call(sent / total * 0.2);
          },
        );
        filename = upload.data?['filename'] as String?;
        if (filename == null || filename.isEmpty) {
          throw const ApiException(
            'The server did not return an uploaded file.',
          );
        }
      }

      final userPrompt = request.prompt.trim();
      final prompt = [
        if (userPrompt.isNotEmpty) userPrompt,
        'Interior design style: ${request.style}.',
        'Room type: ${request.roomType}.',
        'Mood: ${request.mood}.',
        'Budget: ${request.budget}.',
        'Furnishing preference: ${request.furnishing}.',
      ].join(' ');
      final projectResponse = await _dio.post<Map<String, dynamic>>(
        '/api/v1/projects',
        data: {
          'title': '${request.style} ${request.roomType}',
          'prompt': prompt,
          if (filename != null) 'image_filename': filename,
          'room_type': request.roomType,
          'style': request.style,
          'primary_color': '#EDE6D8',
          'secondary_color': '#8A7A62',
          'accent_color': '#2F4A3A',
        },
      );
      final projectJson = projectResponse.data;
      final projectId = projectJson?['id'] as String?;
      if (projectId == null || projectId.isEmpty) {
        throw const ApiException('The server did not return a project ID.');
      }

      final queued = await _dio.post<Map<String, dynamic>>(
        '/api/v2/generations',
        data: {'project_id': projectId, 'prompt': prompt},
      );
      final jobId = queued.data?['job_id'] as String?;
      if (jobId == null || jobId.isEmpty) {
        throw const ApiException('The server did not return a generation job.');
      }

      final outputUrl = await _waitForGeneration(jobId, onProgress);
      final output = await _downloadBytes(outputUrl);
      final colors = _colorsFromProject(projectJson ?? const {});
      final scene = SceneSnapshot(
        palette: colors,
        options: SceneSnapshot.defaultOptions,
      );
      onProgress?.call(1);

      return GenerationResult(
        scene: scene,
        isDemo: false,
        imageUrl: outputUrl,
        projectPrompt: prompt,
        projectId: projectId,
        projectName: projectJson?['title'] as String?,
        originalImage: image,
        renderedImage: output,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 402) {
        throw PaymentRequiredException(apiErrorMessage(error));
      }
      throw ApiException(apiErrorMessage(error));
    }
  }

  Future<String> _waitForGeneration(
    String jobId,
    void Function(double)? onProgress,
  ) async {
    const deadline = Duration(minutes: 5);
    final started = DateTime.now();
    while (DateTime.now().difference(started) < deadline) {
      final elapsedDuration = DateTime.now().difference(started);
      await Future<void>.delayed(
        elapsedDuration < const Duration(seconds: 10)
            ? const Duration(seconds: 1)
            : const Duration(seconds: 2),
      );
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v2/generations/${Uri.encodeComponent(jobId)}',
      );
      final data = response.data;
      final status = (data?['status'] as String? ?? '').toLowerCase();
      final elapsedSeconds = DateTime.now().difference(started).inSeconds;
      onProgress?.call(
        (0.2 + elapsedSeconds / 300 * 0.7).clamp(0.2, 0.9).toDouble(),
      );

      if (status == 'completed' ||
          status == 'complete' ||
          status == 'success') {
        final outputUrl = data?['output_url'] as String?;
        if (outputUrl == null || outputUrl.isEmpty) {
          throw const ApiException(
              'Generation completed, but the server returned no image.');
        }
        return outputUrl;
      }
      if (status == 'failed' || status == 'error') {
        final message = data?['error_message'] as String?;
        throw ApiException(
            message ?? 'The server could not generate this design.');
      }
    }
    throw const ApiException(
        'Design generation is taking too long. Please try again.');
  }

  Future<Uint8List> _downloadBytes(String pathOrUrl) async {
    final uri = Uri.parse(pathOrUrl);
    final response = await _dio.get<List<int>>(
      uri.toString(),
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data == null || data.isEmpty) {
      throw const ApiException('The generated image could not be downloaded.');
    }
    return Uint8List.fromList(data);
  }

  Future<DesignProject> _projectFromJson(Map<String, dynamic> data) async {
    final colors = _colorsFromProject(data);
    final scene = SceneSnapshot(
      palette: colors,
      options: SceneSnapshot.defaultOptions,
    );
    final imageReference = data['original_image_url'] as String? ?? '';
    final filename = imageReference.split('/').last;
    Uint8List? originalImage;
    if (filename.isNotEmpty) {
      originalImage = await _downloadBytes(
        '/api/v1/files/${Uri.encodeComponent(filename)}?kind=uploads',
      );
    }
    final currentImageUrl = data['current_image_url'] as String?;
    final currentImage = currentImageUrl == null || currentImageUrl.isEmpty
        ? null
        : await _downloadBytes(currentImageUrl);
    return DesignProject(
      id: data['id'] as String,
      name: data['title'] as String? ?? 'Untitled design',
      createdAt: DateTime.tryParse(data['created_at'] as String? ?? '') ??
          DateTime.now(),
      roomType: data['room_type'] as String? ?? 'Living Room',
      style: data['style'] as String? ?? 'Modern',
      mood: 'Calm',
      prompt: data['prompt'] as String? ?? '',
      baseline: scene,
      scene: scene,
      originalImage: originalImage,
      renderedImage: currentImage,
      imageUrl: currentImageUrl,
      isDemo: false,
    );
  }

  List<Color> _colorsFromProject(Map<String, dynamic> data) {
    return [
      data['primary_color'] ?? '#EDE6D8',
      data['secondary_color'] ?? '#8A7A62',
      data['accent_color'] ?? '#2F4A3A',
    ].map((value) => hexToColor(value as String)).toList();
  }

  String _safeImageName(String name) {
    final extension = name.split('.').last.toLowerCase();
    return const {'jpg', 'jpeg', 'png', 'gif', 'webp'}.contains(extension)
        ? name
        : 'room.jpg';
  }
}

String apiErrorMessage(Object error) {
  if (error is ApiException) return error.message;
  if (error is DioException) {
    final responseData = error.response?.data;
    if (responseData is Map<String, dynamic>) {
      final detail = responseData['detail'];
      if (detail is String && detail.isNotEmpty) return detail;
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map<String, dynamic> && first['msg'] is String) {
          return first['msg'] as String;
        }
      }
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'The server took too long to respond. Please try again.';
    }
    if (error.response == null) {
      return 'Could not connect to EldorSketch. Check your connection.';
    }
    return 'Request failed (${error.response?.statusCode ?? 'unknown'}).';
  }
  return error.toString();
}
