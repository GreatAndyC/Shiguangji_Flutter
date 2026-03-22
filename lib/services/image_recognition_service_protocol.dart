/// Image Recognition Service Protocol
/// Abstract interface for image-based food recognition
abstract class ImageRecognitionService {
  /// Recognize dish from image
  Future<RecognizedDishResult> recognizeDish(Uint8List imageBytes);
}

/// Recognized dish result
class RecognizedDishResult {
  final String name;
  final double? calorie;
  final String? description;

  RecognizedDishResult({
    required this.name,
    this.calorie,
    this.description,
  });
}

// Import for Uint8List
import 'dart:typed_data';
