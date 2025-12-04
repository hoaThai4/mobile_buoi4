import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;

class CloudinaryService {
  static const cloudName = 'dsgpp1qvx';        // vd: dsqpp1qxv
  static const uploadPreset = 'ml_default';  // vd: flutter_unsigned

  static Future<String?> uploadImage(File file) async {
    final uri = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");

    final req = http.MultipartRequest("POST", uri)
      ..fields['upload_preset'] = uploadPreset         // ⚠️ preset ở form-data
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    try {
      final res = await req.send().timeout(const Duration(seconds: 25));
      final body = await res.stream.bytesToString();

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final decoded = jsonDecode(body);
        return decoded['secure_url'] as String?;
      } else {
        throw Exception('Cloudinary ${res.statusCode}: $body');
      }
    } on TimeoutException {
      throw Exception('Upload Cloudinary bị timeout (25s)');
    } catch (e) {
      throw Exception('Upload Cloudinary lỗi: $e');
    }
  }
}
