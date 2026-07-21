import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditStoryScreen extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> story;

  const EditStoryScreen({
    super.key,
    required this.docId,
    required this.story,
  });

  @override
  State<EditStoryScreen> createState() => _EditStoryScreenState();
}

class _EditStoryScreenState extends State<EditStoryScreen> {
  late TextEditingController placeController;
  late TextEditingController descriptionController;
  late TextEditingController dateController;
  late TextEditingController ratingController;

  @override
  void initState() {
    super.initState();

    placeController =
        TextEditingController(text: widget.story['place']);

    descriptionController =
        TextEditingController(text: widget.story['description']);

    dateController =
        TextEditingController(text: widget.story['date']);

    ratingController =
        TextEditingController(
            text: widget.story['rating'].toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Story"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            TextField(
              controller: placeController,
              decoration: const InputDecoration(
                labelText: "Place",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: "Description",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: dateController,
              decoration: const InputDecoration(
                labelText: "Date",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: ratingController,
              decoration: const InputDecoration(
                labelText: "Rating",
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () async {

                await FirebaseFirestore.instance
                    .collection('stories')
                    .doc(widget.docId)
                    .update({

                  'place': placeController.text,
                  'description': descriptionController.text,
                  'date': dateController.text,
                  'rating': int.parse(ratingController.text),

                });

                Navigator.pop(context);
              },
              child: const Text("UPDATE STORY"),
            ),
          ],
        ),
      ),
    );
  }
}