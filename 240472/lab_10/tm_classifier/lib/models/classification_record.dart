import 'dart:typed_data';
import '../services/classifier.dart';

enum ImageSourceType {
  camera('Camera'),
  gallery('Gallery'),
  url('Web URL');

  const ImageSourceType(this.label);
  final String label;
}

class ClassificationRecord {
  ClassificationRecord({
    required this.bytes,
    required this.predictions,
    required this.source,
    required this.elapsedMs,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  final Uint8List bytes;
  final List<Prediction> predictions;
  final ImageSourceType source;
  final int elapsedMs;
  final DateTime timestamp;

  Prediction get top => predictions.first;
}