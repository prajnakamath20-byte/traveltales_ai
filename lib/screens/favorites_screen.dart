import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FavoritesScreen extends StatelessWidget {
const FavoritesScreen({super.key});

@override
Widget build(BuildContext context) {
final userId = FirebaseAuth.instance.currentUser!.uid;

return Scaffold(
backgroundColor: Colors.grey.shade100,

appBar: AppBar(
elevation: 0,
backgroundColor: Colors.red,
foregroundColor: Colors.white,
centerTitle: true,
title: const Text(
"Favorite Places",
style: TextStyle(
fontWeight: FontWeight.bold,
),
),
),

body: StreamBuilder<QuerySnapshot>(
stream: FirebaseFirestore.instance
.collection("stories")
.where("userId", isEqualTo: userId)
.where("isFavorite", isEqualTo: true)
.snapshots(),
builder: (context, snapshot) {
if (snapshot.connectionState == ConnectionState.waiting) {
return const Center(
child: CircularProgressIndicator(),
);
}

if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
return Center(
child: Padding(
padding: const EdgeInsets.all(30),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Icon(
Icons.favorite_border,
size: 90,
color: Colors.red.shade300,
),
const SizedBox(height: 20),
const Text(
"No Favorite Places Yet",
style: TextStyle(
fontSize: 24,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 10),
Text(
"Start adding your favorite destinations to see them here.",
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 16,
color: Colors.grey.shade600,
),
),
],
),
),
);
}

return ListView.builder(
padding: const EdgeInsets.all(16),
itemCount: snapshot.data!.docs.length,
itemBuilder: (context, index) {
final story = snapshot.data!.docs[index];
final data = story.data() as Map<String, dynamic>;

return Card(
margin: const EdgeInsets.only(bottom: 20),
elevation: 8,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(20),
),
clipBehavior: Clip.antiAlias,
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Stack(
children: [                        if (data["imageUrl"] != null &&
data["imageUrl"].toString().isNotEmpty)
Image.network(
data["imageUrl"],
height: 220,
width: double.infinity,
fit: BoxFit.cover,
)
else
Container(
height: 220,
width: double.infinity,
color: Colors.grey.shade300,
child: const Icon(
Icons.image,
size: 80,
color: Colors.grey,
),
),

Container(
height: 220,
decoration: const BoxDecoration(
gradient: LinearGradient(
begin: Alignment.bottomCenter,
end: Alignment.topCenter,
colors: [
Colors.black54,
Colors.transparent,
],
),
),
),

Positioned(
top: 15,
right: 15,
child: CircleAvatar(
backgroundColor: Colors.white,
child: IconButton(
icon: const Icon(
Icons.favorite,
color: Colors.red,
),
onPressed: () async {
await FirebaseFirestore.instance
.collection("stories")
.doc(story.id)
.update({
"isFavorite": false,
});
},
),
),
),

Positioned(
top: 15,
left: 15,
child: Container(
padding: const EdgeInsets.symmetric(
horizontal: 12,
vertical: 6,
),
decoration: BoxDecoration(
color: Colors.amber,
borderRadius: BorderRadius.circular(20),
),
child: Row(
children: [
const Icon(
Icons.star,
color: Colors.white,
size: 16,
),
const SizedBox(width: 5),
Text(
"${data["rating"]}/5",
style: const TextStyle(
color: Colors.white,
fontWeight: FontWeight.bold,
),
),
],
),
),
),

Positioned(
left: 20,
right: 20,
bottom: 18,
child: Text(
data["place"] ?? "",
style: const TextStyle(
color: Colors.white,
fontSize: 24,
fontWeight: FontWeight.bold,
),
),
),
],
),

Padding(
padding: const EdgeInsets.all(18),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [                          Text(
data["description"] ?? "",
style: const TextStyle(
fontSize: 16,
height: 1.6,
),
),

const SizedBox(height: 18),

Row(
children: [
Container(
padding: const EdgeInsets.symmetric(
horizontal: 12,
vertical: 8,
),
decoration: BoxDecoration(
color: Colors.red.shade50,
borderRadius:
BorderRadius.circular(20),
),
child: Row(
children: [
const Icon(
Icons.calendar_today,
size: 16,
color: Colors.red,
),
const SizedBox(width: 6),
Text(
data["date"] ?? "",
style: const TextStyle(
fontWeight: FontWeight.w600,
),
),
],
),
),
],
),

const SizedBox(height: 20),

SizedBox(
width: double.infinity,
child: ElevatedButton.icon(
onPressed: () async {
await FirebaseFirestore.instance
.collection("stories")
.doc(story.id)
.update({
"isFavorite": false,
});

if (context.mounted) {
ScaffoldMessenger.of(context)
.showSnackBar(
const SnackBar(
content: Text(
"Removed from Favorites",
),
),
);
}
},
icon: const Icon(
Icons.favorite_border,
),
label: const Text(
"Remove from Favorites",
),
style: ElevatedButton.styleFrom(
backgroundColor: Colors.red,
foregroundColor: Colors.white,
padding:
const EdgeInsets.symmetric(
vertical: 14,
),
shape: RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(15),
),
),
),
),                        ],
),
),
],
),
);
},
);
},
),
);
}
}