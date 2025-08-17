import 'dart:typed_data';
import 'package:tflite_flutter/tflite_flutter.dart';

class FaceRecognitionService {
  late Interpreter _interpreter;

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/models/mobile_face_net.tflite',
    );
  }

  // Example inference method
  List runRecognition(Float32List singleInput) {
    // Duplicate the single image for batch size 2
    Float32List input = Float32List(2 * 112 * 112 * 3);
    input.setRange(0, 112 * 112 * 3, singleInput);
    input.setRange(112 * 112 * 3, 2 * 112 * 112 * 3, singleInput);

    // Reshape to [2, 112, 112, 3]
    var inputTensor = input.reshape([2, 112, 112, 3]);
    var output = Float32List(2 * 192).reshape([2, 192]);

    _interpreter.run(inputTensor, output);

    // Return the embedding for the first image
    return output[0];
  }
}
