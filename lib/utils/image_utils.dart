import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// 图片压缩工具
class ImageCompressor {
  /// 压缩图片
  static Future<Uint8List?> compress(
    Uint8List imageBytes, {
    int maxDimension = 800,
    int quality = 80,
  }) async {
    try {
      final codec = await ui.instantiateImageCodec(imageBytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      // 计算缩放比例
      double scale = 1.0;
      if (image.width > maxDimension || image.height > maxDimension) {
        if (image.width > image.height) {
          scale = maxDimension / image.width;
        } else {
          scale = maxDimension / image.height;
        }
      }

      // 如果不需要缩放，直接返回原图（但降低质量）
      if (scale >= 1.0) {
        return imageBytes;
      }

      // 计算新尺寸
      final newWidth = (image.width * scale).round();
      final newHeight = (image.height * scale).round();

      // 使用 Canvas 缩放
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTWH(0, 0, newWidth.toDouble(), newHeight.toDouble()),
        Paint(),
      );

      final picture = recorder.endRecording();
      final resizedImage = await picture.toImage(newWidth, newHeight);
      final byteData = await resizedImage.toByteData(format: ui.ImageByteFormat.png);

      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('图片压缩失败: $e');
      return null;
    }
  }

  /// 获取图片尺寸
  static Future<Size?> getImageSize(Uint8List imageBytes) async {
    try {
      final codec = await ui.instantiateImageCodec(imageBytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      return Size(image.width.toDouble(), image.height.toDouble());
    } catch (e) {
      debugPrint('获取图片尺寸失败: $e');
      return null;
    }
  }
}

/// 颜色工具
class ColorUtils {
  /// 从十六进制字符串创建颜色
  static Color fromHex(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  /// 将颜色转换为十六进制字符串
  static String toHex(Color color, {bool includeAlpha = false}) {
    if (includeAlpha) {
      return '#${color.value.toRadixString(16).padLeft(8, '0')}';
    }
    return '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';
  }
}
