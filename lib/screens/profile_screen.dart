import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
const ProfileScreen({super.key});

@override
Widget build(BuildContext context) {
final user = FirebaseAuth.instance.currentUser;

return Scaffold(
backgroundColor: Colors.grey.shade100,

appBar: AppBar(
elevation: 0,
backgroundColor: Colors.blue,
foregroundColor: Colors.white,
centerTitle: true,
title: const Text(
"My Profile",
style: TextStyle(
fontWeight: FontWeight.bold,
),
),
),

body: FutureBuilder<QuerySnapshot>(
future: FirebaseFirestore.instance
.collection('stories')
.where('userId', isEqualTo: user!.uid)
.get(),
builder: (context, snapshot) {

int totalStories = 0;

if (snapshot.hasData) {
totalStories = snapshot.data!.docs.length;
}

return SingleChildScrollView(
padding: const EdgeInsets.all(20),
child: Column(
children: [

Container(
width: double.infinity,
padding: const EdgeInsets.all(25),
decoration: BoxDecoration(
gradient: const LinearGradient(
colors: [
Color(0xFF1976D2),
Color(0xFF42A5F5),
],
),
borderRadius:
BorderRadius.circular(25),
),
child: Column(
children: [

const CircleAvatar(
radius: 55,
backgroundColor: Colors.white,
child: Icon(
Icons.person,
color: Colors.blue,
size: 60,
),
),

const SizedBox(height: 18),

const Text(
"Traveler",
style: TextStyle(
color: Colors.white,
fontSize: 26,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 8),

Text(
user.email ?? "",
textAlign: TextAlign.center,
style: const TextStyle(
color: Colors.white70,
fontSize: 15,
),
),
],
),
),

const SizedBox(height: 30),

Row(
children: [

Expanded(
child: Card(
elevation: 4,
shape:
RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(
18),
),
child: Padding(
padding:
const EdgeInsets.all(20),
child: Column(
children: [

const Icon(
Icons.article,
color: Colors.blue,
size: 35,
),

const SizedBox(height: 10),

Text(
totalStories
.toString(),
style:
const TextStyle(
fontSize: 26,
fontWeight:
FontWeight.bold,
),
),

const SizedBox(height: 5),

const Text(
"Stories",
style: TextStyle(
color:
Colors.grey,
),
),
],
),
),
),
),

const SizedBox(width: 15),

Expanded(
child: Card(
elevation: 4,
shape:
RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(
18),
),
child: const Padding(
padding:
EdgeInsets.all(20),
child: Column(
children: [

Icon(
Icons.favorite,
color: Colors.red,
size: 35,
),

SizedBox(height: 10),

Text(
"0",
style: TextStyle(
fontSize: 26,
fontWeight:
FontWeight.bold,
),
),

SizedBox(height: 5),

Text(
"Favorites",
style: TextStyle(
color:
Colors.grey,
),
),
],
),
),
),
),
],
),

const SizedBox(height: 25),                Card(
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius:
      BorderRadius.circular(18),
    ),
    child: ListTile(
      leading: const CircleAvatar(
        backgroundColor:
        Color(0xFFE3F2FD),
        child: Icon(
          Icons.email,
          color: Colors.blue,
        ),
      ),
      title: const Text(
        "Email Address",
        style: TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        user.email ?? "",
      ),
    ),
  ),

  const SizedBox(height: 15),

  Card(
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius:
      BorderRadius.circular(18),
    ),
    child: const ListTile(
      leading: CircleAvatar(
        backgroundColor:
        Color(0xFFE8F5E9),
        child: Icon(
          Icons.travel_explore,
          color: Colors.green,
        ),
      ),
      title: Text(
        "TravelTales AI",
        style: TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        "Share stories • Explore places • Plan trips with AI",
      ),
    ),
  ),

  const SizedBox(height: 35),

  SizedBox(
    width: double.infinity,
    height: 55,
    child: ElevatedButton.icon(
      icon: const Icon(
        Icons.logout,
      ),
      label: const Text(
        "Logout",
        style: TextStyle(
          fontSize: 18,
          fontWeight:
          FontWeight.bold,
        ),
      ),
      style:
      ElevatedButton.styleFrom(
        backgroundColor:
        Colors.red,
        foregroundColor:
        Colors.white,
        shape:
        RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(
              15),
        ),
      ),
      onPressed: () async {
        await FirebaseAuth.instance
            .signOut();

        if (context.mounted) {
          Navigator.pop(context);
        }
      },
    ),
  ),

  const SizedBox(height: 20),
],
),
);
},
),
);
}
}