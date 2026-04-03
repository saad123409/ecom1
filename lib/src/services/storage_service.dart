/// Storage Service - Firebase Storage operations
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// Storage Service Provider
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

/// Firebase Storage service for file uploads
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  // Storage paths
  static const String _productImagesPath = 'products/images';
  static const String _productVideosPath = 'products/videos';
  static const String _userAvatarsPath = 'users/avatars';
  static const String _categoryImagesPath = 'categories';
  static const String _bannerImagesPath = 'banners';
  
  // Expose paths for external use
  static String get categoryImagesPath => _categoryImagesPath;
  static String get bannerImagesPath => _bannerImagesPath;

  /// Upload file and return download URL
  Future<String> uploadFile({
    required String path,
    required File file,
    String? fileName,
    Map<String, String>? metadata,
  }) async {
    final name = fileName ?? '${_uuid.v4()}_${DateTime.now().millisecondsSinceEpoch}';
    final extension = file.path.split('.').last;
    final ref = _storage.ref().child('$path/$name.$extension');

    final uploadTask = ref.putFile(
      file,
      SettableMetadata(
        contentType: _getContentType(extension),
        customMetadata: metadata,
      ),
    );

    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  /// Upload bytes (for web)
  Future<String> uploadBytes({
    required String path,
    required Uint8List bytes,
    required String fileName,
    required String contentType,
    Map<String, String>? metadata,
  }) async {
    final name = '${_uuid.v4()}_${DateTime.now().millisecondsSinceEpoch}_$fileName';
    final ref = _storage.ref().child('$path/$name');

    final uploadTask = ref.putData(
      bytes,
      SettableMetadata(
        contentType: contentType,
        customMetadata: metadata,
      ),
    );

    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  /// Upload product image
  Future<String> uploadProductImage(File file, String productId) async {
    return uploadFile(
      path: '$_productImagesPath/$productId',
      file: file,
      metadata: {'productId': productId},
    );
  }

  /// Upload product video
  Future<String> uploadProductVideo(File file, String productId) async {
    return uploadFile(
      path: '$_productVideosPath/$productId',
      file: file,
      metadata: {'productId': productId},
    );
  }

  /// Upload user avatar
  Future<String> uploadUserAvatar(File file, String userId) async {
    return uploadFile(
      path: _userAvatarsPath,
      file: file,
      fileName: userId,
      metadata: {'userId': userId},
    );
  }

  /// Upload user avatar from bytes (web)
  Future<String> uploadUserAvatarBytes(
    Uint8List bytes,
    String userId,
    String fileName,
  ) async {
    return uploadBytes(
      path: _userAvatarsPath,
      bytes: bytes,
      fileName: '${userId}_$fileName',
      contentType: _getContentType(fileName.split('.').last),
      metadata: {'userId': userId},
    );
  }

  /// Delete file by URL
  Future<void> deleteFileByUrl(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      // File might not exist, ignore error
      print('Error deleting file: $e');
    }
  }

  /// Delete file by path
  Future<void> deleteFileByPath(String path) async {
    try {
      await _storage.ref().child(path).delete();
    } catch (e) {
      print('Error deleting file: $e');
    }
  }

  /// Get download URL for a path
  Future<String?> getDownloadUrl(String path) async {
    try {
      return await _storage.ref().child(path).getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  /// Get content type from extension
  String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'mp4':
        return 'video/mp4';
      case 'mov':
        return 'video/quicktime';
      case 'webm':
        return 'video/webm';
      case 'pdf':
        return 'application/pdf';
      default:
        return 'application/octet-stream';
    }
  }

  /// Upload task with progress callback
  UploadTask uploadWithProgress({
    required String path,
    required File file,
    String? fileName,
    Map<String, String>? metadata,
  }) {
    final name = fileName ?? '${_uuid.v4()}_${DateTime.now().millisecondsSinceEpoch}';
    final extension = file.path.split('.').last;
    final ref = _storage.ref().child('$path/$name.$extension');

    return ref.putFile(
      file,
      SettableMetadata(
        contentType: _getContentType(extension),
        customMetadata: metadata,
      ),
    );
  }
}
