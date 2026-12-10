import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

/// Uploads image bytes to a Supabase signed upload URL.
abstract final class ProductImageUploadClient {
  static Future<void> uploadFile({
    required String signedUploadUrl,
    required String localPath,
    required String contentType,
  }) async {
    final bytes = kIsWeb
        ? throw UnsupportedError('Use uploadBytes on web.')
        : await File(localPath).readAsBytes();
    await uploadBytes(
      signedUploadUrl: signedUploadUrl,
      bytes: bytes,
      contentType: contentType,
    );
  }

  static Future<void> uploadBytes({
    required String signedUploadUrl,
    required List<int> bytes,
    required String contentType,
  }) async {
    final response = await http.put(
      Uri.parse(signedUploadUrl),
      headers: <String, String>{
        'Content-Type': contentType,
      },
      body: bytes,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Upload failed with status ${response.statusCode}',
        uri: Uri.parse(signedUploadUrl),
      );
    }
  }

  static const _allowedMime = {'image/jpeg', 'image/png', 'image/webp'};
  static const _allowedExt = {'jpg', 'jpeg', 'png', 'webp'};

  /// Content-type của tệp chọn / thả; `null` nếu không phải JPG, PNG, WebP.
  /// Web: `path` là `blob:…` không đuôi nên ưu tiên `mimeType`, rồi đuôi của `name`, rồi của `path`.
  static String? contentTypeOf(XFile file) {
    final mime = file.mimeType?.toLowerCase();
    if (mime != null && _allowedMime.contains(mime)) return mime;
    for (final candidate in [file.name, file.path]) {
      final dot = candidate.lastIndexOf('.');
      if (dot < 0) continue;
      final ext = candidate.substring(dot + 1).toLowerCase();
      if (_allowedExt.contains(ext)) {
        return contentTypeForFileName('x.$ext');
      }
    }
    return null;
  }

  static String contentTypeForFileName(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) {
      return 'image/png';
    }
    if (lower.endsWith('.webp')) {
      return 'image/webp';
    }
    return 'image/jpeg';
  }
}
