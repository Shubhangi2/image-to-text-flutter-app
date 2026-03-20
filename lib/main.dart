import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OCR Test',
      debugShowCheckedModeBanner: false,
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  String imagePath = "";
  String imageText = "";
  bool isLoading = false;

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  Future<File> _copyToTemp(String sourcePath) async {
    final dir = await getTemporaryDirectory();
    final ext = p.extension(sourcePath);
    final destPath = p.join(dir.path, 'ocr_input$ext');
    return File(sourcePath).copy(destPath);
  }

  Future<void> getTextFromImage(String path) async {
    try {
      setState(() => isLoading = true);
      final tempFile = await _copyToTemp(path);
      final inputImage = InputImage.fromFilePath(tempFile.path);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);

      setState(() {
        imageText = recognizedText.text.trim().isEmpty ? 'No text found' : recognizedText.text;
      });
    } catch (e) {
      print('Error: $e');
      setState(() => imageText = 'Error recognizing text');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> captureImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? photo = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 700,
        maxHeight: 500,
        imageQuality: 60,
      );

      if (photo != null) {
        setState(() => imagePath = photo.path);
        await getTextFromImage(photo.path);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Image not captured")));
        }
      }
    } catch (e) {
      print(e);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Failed to capture image")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                "Recognized text :",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              isLoading
                  ? const CircularProgressIndicator()
                  : Text(
                      imageText,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
              const SizedBox(height: 16),
              InkWell(
                onTap: captureImage,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  width: double.infinity,
                  height: 300,
                  child: imagePath.isEmpty
                      ? const Center(child: Text("Tap to capture image"))
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(File(imagePath), fit: BoxFit.cover),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
