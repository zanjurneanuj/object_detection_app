import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  XFile? _pickedImage;
  bool _isLoading = false;
  List<dynamic> _detections = [];
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _urlController = TextEditingController();

  // pick image
  Future<void> _pick(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, maxWidth: 1280);
      if (picked != null) {
        setState(() {
          _pickedImage = picked;
          _detections = [];
        });
      }
    } catch (e) {
      _showSnack('Image pick error: $e');
    }
  }

  Future<void> _analyzeFile() async {
    if (_pickedImage == null) {
      _showSnack('Choose an image first');
      return;
    }
    setState(() {
      _isLoading = true;
      _detections = [];
    });
    try {
      final dio = Dio();
      final form = FormData.fromMap({
        'file': await MultipartFile.fromFile(_pickedImage!.path, filename: 'image.jpg'),
      });

      final resp = await dio.post(backendUrl, data: form);
      if (resp.statusCode == 200) {
        setState(() {
          _detections = resp.data is List ? resp.data : [];
        });
      } else {
        _showSnack('Server error: ${resp.statusCode}');
      }
    } catch (e) {
      _showSnack('Request failed: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _analyzeUrl() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      _showSnack('Enter an image URL');
      return;
    }
    setState(() {
      _isLoading = true;
      _detections = [];
    });
    try {
      final dio = Dio();
      final resp = await dio.post(backendUrl, data: {'url': url});
      if (resp.statusCode == 200) {
        setState(() {
          _detections = resp.data is List ? resp.data : [];
        });
      } else {
        _showSnack('Server error: ${resp.statusCode}');
      }
    } catch (e) {
      _showSnack('Request failed: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _buildDetectionsList() {
    if (_detections.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Detections',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 8),
        ..._detections.map((d) {
          final name = d['class_name'] ?? d['name'] ?? d['label'] ?? 'unknown';
          final confidence = (d['confidence'] is num) ? (d['confidence'] as num) : 0;
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: Text(name.toString()),
              subtitle: Text('Confidence: ${(confidence * 100).toStringAsFixed(2)}%'),
            ),
          );
        }).toList(),
      ],
    );
  }

  void _logout() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 65,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'Object Detection',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            letterSpacing: 0.5,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_pickedImage != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  File(_pickedImage!.path),
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),

            // Buttons section
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.camera_alt, color: Colors.white), // Explicit white icon
                    label: const Text('Camera'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white, // Text color
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _pick(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.photo_library, color: Colors.white), // Explicit white icon
                    label: const Text('Gallery'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _pick(ImageSource.gallery),
                  ),
                ),

              ],
            ),
            const SizedBox(height: 12),

            if (_pickedImage != null)
              ElevatedButton.icon(
                icon: const Icon(Icons.search),
                label: const Text('Analyze Image'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _analyzeFile,
              ),
            const SizedBox(height: 20),

            // URL input
            TextField(
              controller: _urlController,
              decoration: InputDecoration(
                labelText: 'Analyze by Image URL',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              icon: const Icon(Icons.link),
              label: const Text('Analyze URL'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _analyzeUrl,
            ),
            const SizedBox(height: 20),

            if (_isLoading) const CircularProgressIndicator(),
            _buildDetectionsList(),
          ],
        ),
      ),
    );
  }
}
