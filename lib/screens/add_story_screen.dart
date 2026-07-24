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
  State<AddStoryScreen> createState() =>
      _AddStoryScreenState();
}

class _AddStoryScreenState
    extends State<AddStoryScreen> {

final placeController =
TextEditingController();

final descriptionController =
TextEditingController();

final dateController =
TextEditingController();

final ratingController =
TextEditingController();

final ImagePicker _picker =
ImagePicker();

File? _image;

bool isSaving = false;

Future<void> pickImage() async {

final XFile? picked =
await _picker.pickImage(
source: ImageSource.gallery,
imageQuality: 80,
);

if (picked != null) {

setState(() {

_image = File(picked.path);
});
}
}

Future<String?> uploadImageToCloudinary(
File image) async {

try {

final uri = Uri.parse(
"https://api.cloudinary.com/v1_1/yzrai0he/image/upload",
);

var request =
http.MultipartRequest(
"POST",
uri,
);

request.fields["upload_preset"] =
"traveltales";

request.files.add(
await http.MultipartFile
.fromPath(
"file",
image.path,
),
);

var response =
await request.send();

var body = await response.stream
.bytesToString();

debugPrint(
"Cloudinary Status: ${response.statusCode}");

debugPrint(body);

if (response.statusCode == 200) {

final json =
jsonDecode(body);

return json["secure_url"];
}

return null;

} catch (e) {

debugPrint(
"Cloudinary Error: $e");

return null;
}
}  Future<void> saveStory() async {

if (placeController.text.trim().isEmpty ||
descriptionController.text.trim().isEmpty ||
dateController.text.trim().isEmpty ||
ratingController.text.trim().isEmpty) {

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text(
"Please fill all fields",
),
),
);

return;
}

setState(() {
isSaving = true;
});

try {

String imageUrl = "";

if (_image != null) {

final url =
await uploadImageToCloudinary(
_image!,
);

if (url == null) {

setState(() {
isSaving = false;
});

if (!mounted) return;

ScaffoldMessenger.of(context)
.showSnackBar(
const SnackBar(
content: Text(
"Cloudinary upload failed",
),
),
);

return;
}

imageUrl = url;
}

await FirebaseFirestore.instance
.collection("stories")
.add({

"userId":
FirebaseAuth.instance.currentUser!.uid,

"place":
placeController.text.trim(),

"description":
descriptionController.text.trim(),

"date":
dateController.text.trim(),

"rating":
int.tryParse(
ratingController.text,
) ??
0,

"imageUrl": imageUrl,

"isFavorite": false,

"createdAt": Timestamp.now(),
});

setState(() {
isSaving = false;
});

if (!mounted) return;

ScaffoldMessenger.of(context)
.showSnackBar(
const SnackBar(
content: Text(
"🎉 Story Saved Successfully!",
),
),
);

Navigator.pop(context);

} catch (e) {

setState(() {
isSaving = false;
});

if (!mounted) return;

ScaffoldMessenger.of(context)
.showSnackBar(
SnackBar(
content: Text(
e.toString(),
),
),
);
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor:
Colors.grey.shade100,

appBar: AppBar(
elevation: 0,
backgroundColor: Colors.blue,
foregroundColor: Colors.white,
centerTitle: true,
title: const Text(
"Add Travel Story",
style: TextStyle(
fontWeight: FontWeight.bold,
),
),
),

body: SingleChildScrollView(
padding:
const EdgeInsets.all(20),
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [

Container(
width: double.infinity,
padding:
const EdgeInsets.all(22),
decoration: BoxDecoration(
gradient:
const LinearGradient(
colors: [
Color(0xFF1976D2),
Color(0xFF42A5F5),
],
),
borderRadius:
BorderRadius.circular(
22),
),
child: const Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [

Row(
children: [

Icon(
Icons.travel_explore,
color: Colors.white,
size: 34,
),

SizedBox(width: 12),

Text(
"New Story",
style: TextStyle(
color: Colors.white,
fontSize: 24,
fontWeight:
FontWeight.bold,
),
),
],
),

SizedBox(height: 12),

Text(
"Capture your memories and share your travel experience.",
style: TextStyle(
color: Colors.white70,
fontSize: 15,
height: 1.5,
),
),
],
),
),

const SizedBox(height: 25),            GestureDetector(
onTap: pickImage,
child: Container(
height: 230,
width: double.infinity,
decoration: BoxDecoration(
color: Colors.grey.shade200,
borderRadius:
BorderRadius.circular(20),
border: Border.all(
color: Colors.blue.shade200,
),
),
child: _image == null
? Column(
mainAxisAlignment:
MainAxisAlignment.center,
children: const [

Icon(
Icons.add_a_photo,
size: 60,
color: Colors.blue,
),

SizedBox(height: 15),

Text(
"Tap to Choose Photo",
style: TextStyle(
fontSize: 18,
fontWeight:
FontWeight.bold,
),
),

SizedBox(height: 8),

Text(
"Upload your travel memory",
style: TextStyle(
color: Colors.grey,
),
),
],
)
: ClipRRect(
borderRadius:
BorderRadius.circular(
20),
child: Image.file(
_image!,
fit: BoxFit.cover,
width: double.infinity,
),
),
),
),

const SizedBox(height: 25),

TextField(
controller: placeController,
decoration: InputDecoration(
labelText: "Place",
hintText:
"Enter destination name",
prefixIcon: const Icon(
Icons.location_on,
color: Colors.red,
),
filled: true,
fillColor:
Colors.grey.shade100,
border: OutlineInputBorder(
borderRadius:
BorderRadius.circular(15),
borderSide:
BorderSide.none,
),
),
),

const SizedBox(height: 18),

TextField(
controller:
descriptionController,
maxLines: 5,
decoration: InputDecoration(
labelText: "Description",
hintText:
"Describe your travel experience...",
alignLabelWithHint: true,
prefixIcon: const Padding(
padding: EdgeInsets.only(
bottom: 80,
),
child: Icon(
Icons.description,
color: Colors.blue,
),
),
filled: true,
fillColor:
Colors.grey.shade100,
border: OutlineInputBorder(
borderRadius:
BorderRadius.circular(15),
borderSide:
BorderSide.none,
),
),
),

const SizedBox(height: 18),

TextField(
controller: dateController,
decoration: InputDecoration(
labelText: "Travel Date",
hintText: "DD/MM/YYYY",
prefixIcon: const Icon(
Icons.calendar_today,
color: Colors.green,
),
filled: true,
fillColor:
Colors.grey.shade100,
border: OutlineInputBorder(
borderRadius:
BorderRadius.circular(15),
borderSide:
BorderSide.none,
),
),
),

const SizedBox(height: 18),

TextField(
controller: ratingController,
keyboardType:
TextInputType.number,
decoration: InputDecoration(
labelText: "Rating",
hintText: "1 - 5",
prefixIcon: const Icon(
Icons.star,
color: Colors.amber,
),
filled: true,
fillColor:
Colors.grey.shade100,
border: OutlineInputBorder(
borderRadius:
BorderRadius.circular(15),
borderSide:
BorderSide.none,
),
),
),

const SizedBox(height: 30),            SizedBox(
    width: double.infinity,
    height: 58,
    child: ElevatedButton.icon(
      onPressed: isSaving
          ? null
          : saveStory,
      icon: isSaving
          ? const SizedBox(
        width: 22,
        height: 22,
        child:
        CircularProgressIndicator(
          strokeWidth: 2.5,
          color: Colors.white,
        ),
      )
          : const Icon(
        Icons.cloud_upload,
      ),
      label: Text(
        isSaving
            ? "Saving Story..."
            : "Save Story",
        style: const TextStyle(
          fontSize: 18,
          fontWeight:
          FontWeight.bold,
        ),
      ),
      style:
      ElevatedButton.styleFrom(
        backgroundColor:
        Colors.blue,
        foregroundColor:
        Colors.white,
        elevation: 5,
        shape:
        RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(
              15),
        ),
      ),
    ),
  ),

  const SizedBox(height: 25),
],
),
),
);
}

@override
void dispose() {
  placeController.dispose();
  descriptionController.dispose();
  dateController.dispose();
  ratingController.dispose();
  super.dispose();
}
}