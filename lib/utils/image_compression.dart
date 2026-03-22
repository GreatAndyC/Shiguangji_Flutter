import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:image/image.dart' as img;

/// UIImage 扩展 - 图片压缩相关功能
/// 针对上传和存储优化的图片压缩方法
extension ImageCompression on Uint8List {
  /// 针对上传和存储优化的图片压缩方法
  /// 逻辑：
  /// 1. 尺寸调整：确保长边不超过 maxDimension (默认 800px)，保持等比缩放。
  /// 2. 格式转换：优先尝试转换为 HEIC，质量 0.6，比 JPEG 节省约 50% 空间。
  /// 3. 如果 HEIC 不可用，回退到 JPEG (质量 0.6)。
  ///
  /// - Parameters:
  ///   - maxDimension: 最大边长限制 (像素)，默认 800
  ///   - quality: 压缩质量 (0.0 - 1.0)，默认 0.6
  /// - Returns: 优化后的图片 Uint8List，如果处理失败则返回 null
  Uint8List? optimizedForUpload({int maxDimension = 800, double quality = 0.6}) {
    try {
      // 1. 解码图片
      final image = img.decodeImage(this);
      if (image == null) return null;

      var processedImage = image;

      // 2. 尺寸调整：确保长边不超过 maxDimension
      final currentWidth = processedImage.width;
      final currentHeight = processedImage.height;
      final maxSide = currentWidth > currentHeight ? currentWidth : currentHeight;

      if (maxSide > maxDimension) {
        final scale = maxDimension / maxSide;
        final newWidth = (currentWidth * scale).round();
        final newHeight = (currentHeight * scale).round();

        processedImage = img.copyResize(
          processedImage,
          width: newWidth,
          height: newHeight,
          interpolation: img.Interpolation.linear,
        );
      }

      // 3. 压缩为 JPEG (Flutter 的 image 包暂不支持 HEIC 编码)
      // 质量参数转换为 0-100 范围
      final jpegQuality = (quality * 100).round();

      final jpegData = img.encodeJpg(processedImage, quality: jpegQuality);

      return Uint8List.fromList(jpegData);
    } catch (e) {
      return null;
    }
  }

  /// 专门用于 API 上传的 JPEG 压缩方法（优化内存与兼容性）
  ///
  /// - Parameters:
  ///   - maxDimension: 最大边长限制 (像素)，默认 800
  ///   - quality: 压缩质量 (0.0 - 1.0)，默认 0.6
  /// - Returns: JPEG 格式的图片 Uint8List
  Uint8List? jpegDataOptimized({int maxDimension = 800, double quality = 0.6}) {
    return optimizedForUpload(maxDimension: maxDimension, quality: quality);
  }
}

/// 针对 ui.Image 的压缩扩展
extension UiImageCompression on ui.Image {
  /// 将 ui.Image 转换为压缩后的 JPEG bytes
  Future<Uint8List?> toJpegBytes({int maxDimension = 800, double quality = 0.6}) async {
    try {
      final byteData = await toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final pngBytes = byteData.buffer.asUint8List();
      final image = img.decodeImage(pngBytes);
      if (image == null) return null;

      var processedImage = image;

      // 尺寸调整
      final currentWidth = processedImage.width;
      final currentHeight = processedImage.height;
      final maxSide = currentWidth > currentHeight ? currentWidth : currentHeight;

      if (maxSide > maxDimension) {
        final scale = maxDimension / maxSide;
        final newWidth = (currentWidth * scale).round();
        final newHeight = (currentHeight * scale).round();

        processedImage = img.copyResize(
          processedImage,
          width: newWidth,
          height: newHeight,
          interpolation: img.Interpolation.linear,
        );
      }

      final jpegQuality = (quality * 100).round();
      return Uint8List.fromList(img.encodeJpg(processedImage, quality: jpegQuality));
    } catch (e) {
      return null;
    }
  }
}
