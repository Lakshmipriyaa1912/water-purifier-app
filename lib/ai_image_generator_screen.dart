
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class AIImageGeneratorScreen extends StatefulWidget {
  const AIImageGeneratorScreen({super.key});

  @override
  State<AIImageGeneratorScreen> createState() =>
      _AIImageGeneratorScreenState();
}

class _AIImageGeneratorScreenState
    extends State<AIImageGeneratorScreen> {
  final TextEditingController promptController =
      TextEditingController();

  bool isLoading = false;
  bool isSaving = false;

  Uint8List? generatedImage;
  String? errorMessage;
  String? savedImageUrl;

  final String workerUrl =
      'https://water-purifier-payment.priyaasakthi12.workers.dev';

  Future<void> generateImage() async {
    final prompt = promptController.text.trim();

    if (prompt.isEmpty) {
      setState(() {
        errorMessage = 'Please enter an image description.';
      });
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() {
        errorMessage = 'Please login before generating an image.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      generatedImage = null;
      savedImageUrl = null;
    });

    try {
      final token = await user.getIdToken(true);

      if (token == null) {
        throw Exception('Unable to get Firebase login token.');
      }

      final response = await http.post(
        Uri.parse('$workerUrl/generate-image'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'prompt': prompt,
          'steps': 4,
        }),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode != 200) {
        throw Exception(
          result['error'] ?? 'Image generation failed.',
        );
      }

      if (result['success'] != true ||
          result['imageBase64'] == null) {
        throw Exception(
          result['error'] ?? 'No image was returned.',
        );
      }

      final imageBytes = base64Decode(result['imageBase64']);

      if (!mounted) return;

      setState(() {
        generatedImage = imageBytes;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> saveImageToCloudinary() async {
    if (generatedImage == null) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() {
        errorMessage = 'Please login before saving the image.';
      });
      return;
    }

    setState(() {
      isSaving = true;
      errorMessage = null;
    });

    try {
      final token = await user.getIdToken(true);

      if (token == null) {
        throw Exception('Unable to get Firebase login token.');
      }

      final response = await http.post(
        Uri.parse('$workerUrl/upload-image'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'imageBase64': base64Encode(generatedImage!),
        }),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          result['success'] != true ||
          result['imageUrl'] == null) {
        throw Exception(
          result['error'] ?? 'Image upload failed.',
        );
      }

      if (!mounted) return;

      setState(() {
        savedImageUrl = result['imageUrl'];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Image saved to Cloudinary successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text(
          'AI Image Generator',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Generate Promotional Images',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Describe the image you want FLUX AI to create.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: promptController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText:
                    'Example: A modern white RO water purifier in a premium kitchen',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : generateImage,
                icon: const Icon(Icons.auto_awesome),
                label: Text(
                  isLoading ? 'Generating...' : 'Generate Image',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),

            if (isLoading)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('FLUX AI is creating your image...'),
                  ],
                ),
              ),

            if (errorMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            if (generatedImage != null) ...[
              const Text(
                'Generated Image',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  generatedImage!,
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: isSaving
                      ? null
                      : saveImageToCloudinary,
                  icon: const Icon(Icons.cloud_upload),
                  label: Text(
                    isSaving
                        ? 'Saving to Cloudinary...'
                        : 'Save to Cloudinary',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              if (isSaving) ...[
                const SizedBox(height: 12),
                const Center(
                  child: CircularProgressIndicator(),
                ),
              ],

              if (savedImageUrl != null) ...[
                const SizedBox(height: 18),
                const Text(
                  'Cloudinary Image URL',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                SelectableText(
                  savedImageUrl!,
                  style: const TextStyle(color: Colors.blue),
                ),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: Colors.green,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Image saved successfully!',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
