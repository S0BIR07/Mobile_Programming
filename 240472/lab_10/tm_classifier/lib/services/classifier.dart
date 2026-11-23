import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class Prediction {
  const Prediction(this.label, this.confidence);
  final String label;
  final double confidence; // 0.0 to 1.0
}

/// "0 Mug\n1 Bottle\n" -> ['Mug', 'Bottle']. Pure & unit-testable.
List<String> parseLabels(String raw) => [
      for (final line in raw.split(RegExp(r'\r?\n')))
        if (line.trim().isNotEmpty)
          line.trim().replaceFirst(RegExp(r'^\d+\s+'), ''),
    ];

class Classifier {
  Classifier._(this._interpreter, this.labels, this.modelAssetPath);

  final Interpreter _interpreter;
  final List<String> labels;
  final String modelAssetPath;

  static const int inputSize = 224;
  static const String defaultModelPath = 'assets/model/model_unquant.tflite';
  static const String defaultLabelsPath = 'assets/model/labels.txt';

  static Future<Classifier> load({
    String modelPath = defaultModelPath,
    String labelsPath = defaultLabelsPath,
  }) async {
    final interpreter = await Interpreter.fromAsset(modelPath);
    final rawLabels = await rootBundle.loadString(labelsPath);
    final labels = parseLabels(rawLabels);
    if (labels.isEmpty) {
      interpreter.close();
      throw StateError('Labels file at $labelsPath is empty.');
    }
    return Classifier._(interpreter, labels, modelPath);
  }

  List<Prediction> classify(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const FormatException('Not a readable image file.');
    }

    final oriented = img.bakeOrientation(decoded);
    final square = img.copyResizeCropSquare(oriented, size: inputSize);

    // Shape: [1, 224, 224, 3] normalized to [-1.0, 1.0]
    final input = [
      List.generate(
        inputSize,
        (y) => List.generate(inputSize, (x) {
          final p = square.getPixel(x, y);
          return [
            p.r / 127.5 - 1.0,
            p.g / 127.5 - 1.0,
            p.b / 127.5 - 1.0,
          ];
        }),
      ),
    ];

    // Shape: [1, numClasses]
    final output = [List<double>.filled(labels.length, 0.0)];
    _interpreter.run(input, output);

    final probs = output.first;
    final predictions = [
      for (var i = 0; i < labels.length; i++)
        Prediction(labels[i], probs[i].toDouble()),
    ]..sort((a, b) => b.confidence.compareTo(a.confidence));

    return predictions;
  }

  void close() => _interpreter.close();
}