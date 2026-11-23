import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ImageSourceException implements Exception {
  const ImageSourceException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ImageSources {
  final _picker = ImagePicker();

  Future<Uint8List?> fromCamera() async {
    final shot = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
    );
    return shot == null ? null : await shot.readAsBytes();
  }

  Future<Uint8List?> fromGallery() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
    );
    return picked == null ? null : await picked.readAsBytes();
  }

  Future<Uint8List> fromUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || !uri.hasScheme || (!uri.isScheme('http') && !uri.isScheme('https'))) {
      throw const ImageSourceException('Enter a valid http:// or https:// image URL.');
    }

    final http.Response response;
    try {
      response = await http.get(uri).timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const ImageSourceException('Request timed out after 10 seconds.');
    } on SocketException {
      throw const ImageSourceException('No internet connection or host unreachable.');
    } catch (e) {
      throw ImageSourceException('Failed to download image: $e');
    }

    if (response.statusCode != 200) {
      throw ImageSourceException('Server returned HTTP ${response.statusCode}.');
    }

    final contentType = response.headers['content-type'] ?? '';
    if (!contentType.toLowerCase().startsWith('image/')) {
      throw ImageSourceException(
        'URL did not return an image (Content-Type: ${contentType.isEmpty ? "unknown" : contentType}).',
      );
    }

    return response.bodyBytes;
  }
}