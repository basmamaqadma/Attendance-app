import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sign_language/data/auth_service.dart';
import 'package:sign_language/viewes/pages/face_recognition_service.dart';
import 'package:sign_language/viewes/widgets/face_detection_widget.dart';
import 'package:sign_language/viewes/widgets/square_tile_box.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image/image.dart' as img;
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

class HomePage extends StatefulWidget {
  final void Function(File image)? onImageCaptured;
  const HomePage({super.key, this.onImageCaptured});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  File? file;
  Future<void> _captureImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        file = File(pickedFile.path);
      });
      if (widget.onImageCaptured != null) {
        widget.onImageCaptured!(file!);
      }
      await uploadImageToSupabase(file!);
    }
  }

  Future<String?> uploadImageToSupabase(File file) async {
    final supabase = Supabase.instance.client;
    final fileName = 'images/${DateTime.now().millisecondsSinceEpoch}.jpg';

    final response = await supabase.storage
        .from('images') // Create a bucket in Supabase Storage UI, e.g. 'images'
        .upload(fileName, file);

    if (response.isEmpty) {
      // Success, get public URL
      final publicUrl = supabase.storage.from('images').getPublicUrl(fileName);
      print('Image uploades : $publicUrl');
      return publicUrl;
    } else {
      // Error
      print('Upload error: $response');
      return null;
    }
  }

  final AuthService _authService = AuthService();
  dynamic user;

  void signOut() async {
    _authService.signOut();
  }

  @override
  void initState() {
    super.initState();
    user = _authService.getCurrentUserEmail();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 30),
              Row(
                children: [
                  Text("Hello", style: TextStyle(fontSize: 20.0)),
                  SizedBox(width: 10.0),
                  Text(
                    user,
                    style: TextStyle(
                      fontFamily: "LXGWMarkerGothic",
                      fontSize: 25.0,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),

              /*  ElevatedButton.icon(
                icon: const Icon(Icons.camera),
                label: const Text("Capture Picture"),
                onPressed: _captureImage,
              ),
              if (file != null)
                Container(
                  margin: EdgeInsets.symmetric(
                    horizontal: 30.0,
                    vertical: 30.0,
                  ),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.deepPurple, // Frame color
                      width: 6.0, // Frame thickness
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 120,
                    backgroundImage: FileImage(
                      file!,
                    ), // <-- This makes the image rounded
                    backgroundColor: Colors.grey[200],
                  ),
                ),
              ElevatedButton.icon(
                icon: const Icon(Icons.folder),
                label: const Text("Uploaded Picture"),
                onPressed: file != null
                    ? () => uploadImageToSupabase(file!)
                    : null,
              ),
               */
              SizedBox(height: 200.0),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FaceDetectionWidget(),
                  SizedBox(width: 20.0),
                  GestureDetector(
                    onTap: () async {
                      final picker = ImagePicker();
                      final pickedFile = await picker.pickImage(
                        source: ImageSource.camera,
                      );

                      if (pickedFile != null) {
                        // Preprocess image as before...
                        final imageBytes = await pickedFile.readAsBytes();
                        img.Image? image = img.decodeImage(imageBytes);
                        img.Image resized = img.copyResize(
                          image!,
                          width: 112,
                          height: 112,
                        );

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

                        // Show dialog to enter name
                        String? enteredName = await showDialog<String>(
                          context: context,
                          builder: (context) {
                            String name = '';
                            return AlertDialog(
                              title: Text('Enter Name'),
                              content: TextField(
                                onChanged: (value) => name = value,
                                decoration: InputDecoration(hintText: "Name"),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(name),
                                  child: Text('Save'),
                                ),
                              ],
                            );
                          },
                        );
                        // final user = Supabase.instance.client.auth.currentUser;
                        if (enteredName != null && enteredName.isNotEmpty) {
                          final faceService = FaceRecognitionService();
                          await faceService.loadModel();
                          final embedding = faceService.runRecognition(input);

                          final supabase = Supabase.instance.client;
                          final newUserId = Uuid().v4();

                          await supabase.from('face_embeddings').insert({
                            'user_id': newUserId,
                            'name': enteredName, // Save the entered name
                            'embedding': embedding is Float32List
                                ? embedding.toList()
                                : embedding,
                          });
                          print(supabase);
                        }

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Face registered for $enteredName!'),
                          ),
                        );
                      }
                    },
                    child: SquareTileBox(
                      imagePath: "assets/images/capture.png",
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
