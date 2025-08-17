import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:sign_language/viewes/pages/face_recognition_service.dart';
import 'package:sign_language/viewes/widgets/square_tile_box.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image/image.dart' as img;

class FaceDetectionWidget extends StatefulWidget {
  const FaceDetectionWidget({super.key});

  @override
  State<FaceDetectionWidget> createState() => _FaceDetectionWidgetState();
}

class _FaceDetectionWidgetState extends State<FaceDetectionWidget> {
  File? _image;
  final String _result = '';
  //final studentId = Uuid().v4();

  Future<void> _pickImageAndDetectFace() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      final inputImage = InputImage.fromFile(File(pickedFile.path));
      final faceDetector = GoogleMlKit.vision.faceDetector();
      final faces = await faceDetector.processImage(inputImage);

      setState(() {
        _image = File(pickedFile.path);
        //  _result = faces.isNotEmpty
        //    ? 'Face detected! (${faces.length})'
        //    : 'No face detected.';
      });

      // Preprocess image as before...
      final imageBytes = await pickedFile.readAsBytes();
      img.Image? image = img.decodeImage(imageBytes);
      img.Image resized = img.copyResize(image!, width: 112, height: 112);

      Float32List input = Float32List(112 * 112 * 3);
      int index = 0;
      for (int y = 0; y < 112; y++) {
        for (int x = 0; x < 112; x++) {
          final pixel = resized.getPixel(x, y);
          input[index++] = pixel.r / 255.0;
          input[index++] = pixel.g / 255.0;
          input[index++] = pixel.b / 255.0;
        }
      }
      final faceService = FaceRecognitionService();
      await faceService.loadModel();
      final embedding = faceService.runRecognition(input);
      // conversion

      final supbase = Supabase.instance.client;
      final response = await supbase.from('face_embeddings').select();
      final embeddings = response
          .map((row) => List<double>.from(row['embedding']))
          .toList();
      final names = response.map((row) => row['name'] as String).toList();
      final userIds = response.map((row) => row['user_id'] as String).toList();
      //compare the captured embedding with registered
      double cosineSimilarity(List<double> a, List<double> b) {
        double dot = 0, normA = 0, normB = 0;
        for (int i = 0; i < a.length; i++) {
          dot += a[i] * b[i];
          normA += a[i] * a[i];
          normB += b[i] * b[i];
        }
        return dot / (sqrt(normA) * sqrt(normB));
      }

      //Find the best match
      double bestScore = -1;
      int bestIndex = -1;
      for (int i = 0; i < embeddings.length; i++) {
        double score = cosineSimilarity(
          List<double>.from(embedding),
          List<double>.from(embeddings[i]),
        );
        if (score > bestScore) {
          bestScore = score;
          bestIndex = i;
        }
      }

      // Now, after the loop, show only one SnackBar
      if (bestScore > 0.5) {
        final matchedUserId = userIds[bestIndex];
        final now = DateTime.now();
        await supbase.from("attendance").insert({
          'user_id': matchedUserId,
          'name': names[bestIndex],
          'timestamp': DateTime.now().toIso8601String(),
          'date':
              "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${names[bestIndex]} is marked present')),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('No matching face found')));
      }
      faceDetector.close();
    }
  }

  /*Future<void> _uploadImageToSupabase() async {
    final supabase = Supabase.instance.client;
    // final userId = 'your_user_id'; // Replace with the actual user ID
    final uploadedImageUrl =
        'your_image_url'; // Replace with the uploaded image URL
    await supabase.from('student_data').insert({
      'user_id': studentId,
      'timestamp': DateTime.now().toIso8601String(),
      'image_url': uploadedImageUrl, // if you upload the image
    });
  }
*/
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () async {
            await _pickImageAndDetectFace();

            //  await _uploadImageToSupabase();
          },
          child: SquareTileBox(imagePath: "assets/images/check.png"),
        ),
      ],
    );
  }
}
