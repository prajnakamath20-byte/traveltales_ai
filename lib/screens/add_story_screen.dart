// add_story_screen.dart
//
// NOTE:
// This is a starter template showing the structure needed for:
// - Image Picker
// - Cloudinary upload
// - Firebase Auth
// - Firestore save
//
// Replace your existing add_story_screen.dart with this template and
// complete any project-specific imports if needed.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class AddStoryScreen extends StatefulWidget {
  const AddStoryScreen({super.key});

  @override
  State<AddStoryScreen> createState() => _AddStoryScreenState();
}

class _AddStoryScreenState extends State<AddStoryScreen> {
  final placeController = TextEditingController();
  final descriptionController = TextEditingController();
  final dateController = TextEditingController();
  final ratingController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  File? _image;

  Future<void> pickImage() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
    }
  }

  Future<String?> uploadImageToCloudinary(File image) async {
    try {
      final uri = Uri.parse(
        "https://api.cloudinary.com/v1_1/yzrai0he/image/upload",
      );

      var request = http.MultipartRequest("POST", uri);

      request.fields["upload_preset"] = "traveltales";

      request.files.add(
        await http.MultipartFile.fromPath(
          "file",
          image.path,
        ),
      );

      var response = await request.send();

      var body = await response.stream.bytesToString();

      debugPrint("Cloudinary Status: ${response.statusCode}");
      debugPrint("Cloudinary Body: $body");

      if (response.statusCode == 200) {
        final json = jsonDecode(body);
        return json["secure_url"];
      }

      return null;
    } catch (e) {
      debugPrint("Cloudinary Error: $e");
      return null;
    }
  }

  Future<void> saveStory() async {
    print("SAVE BUTTON CLICKED");
    try {
      String imageUrl = "";
      if (_image != null) {
        debugPrint("Image selected: ${_image!.path}");

        final url = await uploadImageToCloudinary(_image!);

        debugPrint("Returned URL = $url");

        if (url == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Cloudinary upload failed"),
            ),
          );
          return;
        }

        imageUrl = url;
      }

      await FirebaseFirestore.instance.collection("stories").add({
        "userId": FirebaseAuth.instance.currentUser!.uid,
        "place": placeController.text.trim(),
        "description": descriptionController.text.trim(),
        "date": dateController.text.trim(),
        "rating": int.tryParse(ratingController.text) ?? 0,
        "imageUrl": imageUrl,
        "createdAt": Timestamp.now(),
      });
      print("Saved imageUrl = $imageUrl");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Story Saved Successfully!")),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Travel Story")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickImage,
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _image == null
                    ? const Center(child: Text("Tap to choose photo"))
                    : ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(_image!, fit: BoxFit.cover),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(controller: placeController, decoration: const InputDecoration(labelText: "Place")),
            TextField(controller: descriptionController, decoration: const InputDecoration(labelText: "Description")),
            TextField(controller: dateController, decoration: const InputDecoration(labelText: "Date")),
            TextField(controller: ratingController, decoration: const InputDecoration(labelText: "Rating")),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveStory,
              child: const Text("SAVE STORY"),
            ),
          ],
        ),
      ),
    );
  }
}
