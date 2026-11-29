import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../core/app_exception.dart';
import '../../core/cloudinary_config.dart';
import '../../domain/photo_rules.dart';

class PhotoService {
  PhotoService({ImagePicker? picker, http.Client? client})
      : _picker = picker ?? ImagePicker(),
        _client = client ?? http.Client();

  final ImagePicker _picker;
  final http.Client _client;

  /// Opens the gallery. Returns null if the person cancels.
  /// The picture is shrunk first, so uploads are small and fast.
  Future<XFile?> pick() => _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
      );

  /// Sends the picture to Cloudinary with the unsigned preset.
  /// No secret is used. Returns the secure web address of the photo.
  Future<String> upload(XFile file) async {
    if (!CloudinaryConfig.isConfigured) {
      throw const AppException(
          'Photo upload is not set up yet. Add your Cloudinary cloud name and upload preset in lib/core/cloudinary_config.dart.');
    }

    final bytes = await file.readAsBytes();
    if (bytes.length > PhotoRules.maxBytes) {
      throw const AppException('That photo is too big. Choose one under 8 MB.');
    }

    final request =
        http.MultipartRequest('POST', Uri.parse(CloudinaryConfig.uploadUrl))
          ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
          ..files.add(
              http.MultipartFile.fromBytes('file', bytes, filename: 'photo.jpg'));

    final streamed =
        await _client.send(request).timeout(const Duration(seconds: 60));
    final res = await http.Response.fromStream(streamed);

    Map<String, dynamic> body;
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      body = const {};
    }

    if (res.statusCode != 200) {
      final msg =
          ((body['error'] as Map?)?['message'] ?? '').toString().toLowerCase();
      if (msg.contains('preset')) {
        throw const AppException(
            'The upload preset was not found or is not Unsigned. Check the names in cloudinary_config.dart.');
      }
      throw const AppException('Could not upload the photo. Try again.');
    }

    final url = body['secure_url'] as String?;
    if (url == null || !PhotoRules.isValidUrl(url)) {
      throw const AppException('The photo server sent an unexpected answer.');
    }
    return url;
  }
}