import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class ImageCompressionService {
  static const int _maxFileSizeBytes = 1024 * 1024; // 1MB
  static const int _maxWidth = 1920;
  static const int _maxHeight = 1080;
  static const int _quality = 85;

  /// Compress image file to meet size and quality requirements
  /// Returns compressed image file path
  static Future<String> compressImage(String imagePath) async {
    try {
      final originalFile = File(imagePath);
      final originalBytes = await originalFile.readAsBytes();
      
      // If already under size limit, return original
      if (originalBytes.length <= _maxFileSizeBytes) {
        return imagePath;
      }

      // Decode image
      final image = img.decodeImage(originalBytes);
      if (image == null) {
        throw Exception('Failed to decode image');
      }

      // Resize if necessary
      img.Image resizedImage = image;
      if (image.width > _maxWidth || image.height > _maxHeight) {
        resizedImage = img.copyResize(
          image,
          width: image.width > _maxWidth ? _maxWidth : null,
          height: image.height > _maxHeight ? _maxHeight : null,
          maintainAspect: true,
        );
      }

      // Compress with quality setting
      final compressedBytes = img.encodeJpg(resizedImage, quality: _quality);
      
      // If still too large, reduce quality further
      Uint8List finalBytes = compressedBytes;
      int currentQuality = _quality;
      
      while (finalBytes.length > _maxFileSizeBytes && currentQuality > 20) {
        currentQuality -= 10;
        finalBytes = img.encodeJpg(resizedImage, quality: currentQuality);
      }

      // Save compressed image
      final tempDir = await getTemporaryDirectory();
      final fileName = 'compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final compressedFile = File('${tempDir.path}/$fileName');
      await compressedFile.writeAsBytes(finalBytes);

      return compressedFile.path;
    } catch (e) {
      // If compression fails, return original path
      return imagePath;
    }
  }

  /// Compress multiple images in parallel
  static Future<List<String>> compressImages(List<String> imagePaths) async {
    final futures = imagePaths.map((path) => compressImage(path));
    return await Future.wait(futures);
  }

  /// Get compressed image size info
  static Future<Map<String, dynamic>> getImageInfo(String imagePath) async {
    try {
      final file = File(imagePath);
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      
      return {
        'fileSizeBytes': bytes.length,
        'fileSizeMB': (bytes.length / (1024 * 1024)).toStringAsFixed(2),
        'width': image?.width ?? 0,
        'height': image?.height ?? 0,
        'isCompressed': bytes.length <= _maxFileSizeBytes,
      };
    } catch (e) {
      return {
        'fileSizeBytes': 0,
        'fileSizeMB': '0.00',
        'width': 0,
        'height': 0,
        'isCompressed': false,
        'error': e.toString(),
      };
    }
  }

  /// Clean up temporary compressed images
  static Future<void> cleanupTempImages() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final files = tempDir.listSync();
      
      for (final file in files) {
        if (file is File && file.path.contains('compressed_')) {
          final stat = await file.stat();
          final age = DateTime.now().difference(stat.modified);
          
          // Delete files older than 1 hour
          if (age.inHours > 1) {
            await file.delete();
          }
        }
      }
    } catch (e) {
      // Ignore cleanup errors
    }
  }
}