import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class FaceEmbeddingService {
  static final FaceEmbeddingService _instance =
  FaceEmbeddingService._internal();

  factory FaceEmbeddingService() => _instance;

  FaceEmbeddingService._internal();

  Interpreter? interpreter;
  var output = [];

  bool get isLoaded => interpreter != null;

  Future<void> loadModel() async {
    if (interpreter != null) return;
    interpreter = await Interpreter.fromAsset('assets/modal/facenet.tflite');
  }

  List<double> getEmbedding(img.Image image) {
    if (interpreter == null) {
      throw Exception("FaceNet model not loaded");
    }

    final resized = img.copyResize(image, width: 160, height: 160);

    final input = List.generate(
      1,
          (_) => List.generate(
        160,
            (y) => List.generate(160, (x) {
          final pixel = resized.getPixel(x, y);
          return [
            (pixel.r - 128) / 128,
            (pixel.g - 128) / 128,
            (pixel.b - 128) / 128,
          ];
        }),
      ),
    );

    final outputTensor = interpreter!.getOutputTensor(0);
    final embeddingSize = outputTensor.shape[1];

    output = List.generate(1, (_) => List.filled(embeddingSize, 0.0));

    interpreter!.run(input, output);

    return output[0];
  }
}
