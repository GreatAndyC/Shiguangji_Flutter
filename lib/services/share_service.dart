import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';

/// Share Service for exporting and sharing content
class ShareService {
  static final ShareService shared = ShareService();

  ShareService();

  /// Save image to gallery
  Future<bool> saveToGallery(Uint8List imageBytes) async {
    try {
      final result = await ImageGallerySaver.saveImage(
        imageBytes,
        quality: 100,
        name: 'shiguangji_${DateTime.now().millisecondsSinceEpoch}',
      );
      return result['isSuccess'] == true;
    } catch (e) {
      debugPrint('Failed to save image to gallery: $e');
      return false;
    }
  }

  /// Share text content
  Future<void> shareText(String text) async {
    await Share.share(text, subject: '食光机分享');
  }

  /// Share file
  Future<void> shareFile(String filePath, {String? subject}) async {
    await Share.shareXFiles(
      [XFile(filePath)],
      subject: subject ?? '食光机分享',
    );
  }

  /// Share multiple files
  Future<void> shareFiles(List<String> filePaths, {String? subject}) async {
    await Share.shareXFiles(
      filePaths.map((p) => XFile(p)).toList(),
      subject: subject ?? '食光机分享',
    );
  }
}
