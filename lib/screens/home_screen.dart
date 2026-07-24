import 'ai_trip_planner_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/weather_service.dart';

import 'login_screen.dart';
import 'add_story_screen.dart';
import 'edit_story_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';
import 'dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
final WeatherService weatherService = WeatherService();

String searchText = "";

Future<void> openMap(String place) async {
final Uri googleMapsUrl = Uri.parse(
"https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(place)}",
);

try {
await launchUrl(
googleMapsUrl,
mode: LaunchMode.externalApplication,
);
} catch (e) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
"Could not open Google Maps: $e",
),
),
);
}
}

Widget quickActionCard({
required IconData icon,
required String title,
required Color color,
required VoidCallback onTap,
}) {
return InkWell(
borderRadius: BorderRadius.circular(18),
onTap: onTap,
child: Container(
padding: const EdgeInsets.symmetric(
vertical: 18,
),
decoration: BoxDecoration(
color: color.withOpacity(.12),
borderRadius: BorderRadius.circular(18),
),
child: Column(
children: [
Icon(
icon,
color: color,
size: 34,
),
const SizedBox(height: 10),
Text(
title,
textAlign: TextAlign.center,
style: TextStyle(
color: color,
fontWeight: FontWeight.bold,
fontSize: 14,
),
),
],
),
),
);
}

Widget buildWeatherWidget(String place) {
return FutureBuilder<Map<String, dynamic>?>(
future: weatherService.getWeather(place),
builder: (context, snapshot) {
if (snapshot.connectionState ==
ConnectionState.waiting) {
return const Padding(
padding: EdgeInsets.symmetric(
vertical: 10,
),
child: Center(
child: CircularProgressIndicator(),
),
);
}

if (!snapshot.hasData ||
snapshot.data == null) {
return const SizedBox();
}

final weather = snapshot.data!;

final temperature =
weather["main"]["temp"];
final humidity =
weather["main"]["humidity"];
final condition =
weather["weather"][0]["main"];

return Card(
elevation: 0,
color: Colors.lightBlue.shade50,
shape: RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(15),
),
child: Padding(
padding: const EdgeInsets.all(15),
child: Row(
mainAxisAlignment:
MainAxisAlignment.spaceAround,
children: [
Column(
children: [
const Icon(
Icons.thermostat,
color: Colors.red,
),
const SizedBox(height: 5),
Text("$temperature°C"),
],
),
Column(
children: [
const Icon(
Icons.cloud,
color: Colors.blueGrey,
),
const SizedBox(height: 5),
Text(condition),
],
),
Column(
children: [
const Icon(
Icons.water_drop,
color: Colors.blue,
),
const SizedBox(height: 5),
Text("$humidity%"),
],
),
],
),
),
);
},
);
}  @override
Widget build(BuildContext context) {
final String currentUserId =
FirebaseAuth.instance.currentUser!.uid;

return Scaffold(
appBar: AppBar(
elevation: 0,
backgroundColor: Colors.blue,
foregroundColor: Colors.white,
title: const Text(
"TravelTales AI",
style: TextStyle(
fontWeight: FontWeight.bold,
letterSpacing: 1,
),
),
actions: [

IconButton(
tooltip: "Profile",
icon: const Icon(Icons.person),
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) =>
const ProfileScreen(),
),
);
},
),

IconButton(
tooltip: "Logout",
icon: const Icon(Icons.logout),
onPressed: () async {
await FirebaseAuth.instance
.signOut();

if (context.mounted) {
Navigator.pushAndRemoveUntil(
context,
MaterialPageRoute(
builder: (_) =>
const LoginScreen(),
),
(route) => false,
);
}
},
),
],
),

body: Column(
children: [

// Welcome Banner
Container(
width: double.infinity,
padding: const EdgeInsets.fromLTRB(
20,
20,
20,
25,
),
decoration: const BoxDecoration(
color: Colors.blue,
borderRadius: BorderRadius.only(
bottomLeft: Radius.circular(28),
bottomRight: Radius.circular(28),
),
),
child: const Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [

Text(
"Good Morning 👋",
style: TextStyle(
color: Colors.white,
fontSize: 28,
fontWeight: FontWeight.bold,
),
),

SizedBox(height: 8),

Text(
"Ready for your next adventure?\nCapture every journey beautifully.",
style: TextStyle(
color: Colors.white70,
fontSize: 16,
),
),
],
),
),

// Quick Actions
Padding(
padding: const EdgeInsets.all(16),
child: Row(
children: [

Expanded(
child: quickActionCard(
icon: Icons.auto_awesome,
title: "AI Planner",
color: Colors.deepPurple,
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) =>
const AITripPlannerScreen(),
),
);
},
),
),

const SizedBox(width: 12),

Expanded(
child: quickActionCard(
icon: Icons.dashboard,
title: "Dashboard",
color: Colors.orange,
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) =>
const DashboardScreen(),
),
);
},
),
),

const SizedBox(width: 12),

Expanded(
child: quickActionCard(
icon: Icons.favorite,
title: "Favorites",
color: Colors.red,
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) =>
const FavoritesScreen(),
),
);
},
),
),
],
),
),

// Search Bar
Padding(
padding: const EdgeInsets.symmetric(
horizontal: 16,
),
child: TextField(
decoration: InputDecoration(
hintText:
"Search destinations...",
prefixIcon:
const Icon(Icons.search),
filled: true,
fillColor: Colors.grey.shade100,
border: OutlineInputBorder(
borderRadius:
BorderRadius.circular(15),
borderSide: BorderSide.none,
),
),
onChanged: (value) {
setState(() {
searchText =
value.toLowerCase();
});
},
),
),

const SizedBox(height: 10),

Expanded(
child: StreamBuilder<QuerySnapshot>(
stream: FirebaseFirestore.instance
.collection("stories")
.where(
"userId",
isEqualTo: currentUserId,
)
.snapshots(),
builder: (context, snapshot) {

if (snapshot.connectionState ==
ConnectionState.waiting) {
return const Center(
child:
CircularProgressIndicator(),
);
}

if (snapshot.hasError) {
return Center(
child: Text(
snapshot.error.toString(),
),
);
}

if (!snapshot.hasData ||
snapshot.data!.docs.isEmpty) {
return Center(
child: SingleChildScrollView(
child: Padding(
padding:
const EdgeInsets.all(30),
child: Column(
mainAxisAlignment:
MainAxisAlignment
.center,
children: const [

Icon(
Icons.travel_explore,
size: 90,
color: Colors.blue,
),

SizedBox(height: 20),

Text(
"No Travel Stories Yet!",
style: TextStyle(
fontSize: 24,
fontWeight:
FontWeight.bold,
),
),

SizedBox(height: 10),

Text(
"Tap the + button below and start creating your travel memories.",
textAlign:
TextAlign.center,
style: TextStyle(
fontSize: 16,
color: Colors.grey,
),
),
],
),
),
),
);
}

return ListView.builder(
padding: const EdgeInsets.only(
left: 14,
right: 14,
bottom: 90,
),
itemCount:
snapshot.data!.docs.length,
itemBuilder:
(context, index) {                    final story =
snapshot.data!.docs[index];

final data =
story.data()
as Map<String, dynamic>;

final place =
(data["place"] ?? "")
.toString()
.toLowerCase();

if (!place.contains(searchText)) {
return const SizedBox.shrink();
}

return Card(
margin: const EdgeInsets.only(
bottom: 20,
),
elevation: 8,
shape: RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(22),
),
clipBehavior: Clip.antiAlias,
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [

// ===========================
// Hero Image
// ===========================

if (data["imageUrl"] != null &&
data["imageUrl"]
.toString()
.isNotEmpty)

Stack(
children: [

SizedBox(
width: double.infinity,
height: 240,
child: Image.network(
data["imageUrl"],
fit: BoxFit.cover,
),
),

Container(
height: 240,
decoration: BoxDecoration(
gradient:
LinearGradient(
begin:
Alignment.topCenter,
end: Alignment
.bottomCenter,
colors: [
Colors.transparent,
Colors.black
.withOpacity(
.65),
],
),
),
),

Positioned(
left: 18,
bottom: 18,
child: Column(
crossAxisAlignment:
CrossAxisAlignment
.start,
children: [

Text(
data["place"],
style:
const TextStyle(
color:
Colors.white,
fontSize: 26,
fontWeight:
FontWeight
.bold,
),
),

const SizedBox(
height: 6),

Row(
children: [

const Icon(
Icons
.location_on,
color:
Colors.white,
size: 18,
),

const SizedBox(
width: 5),

const Text(
"Travel Story",
style:
TextStyle(
color: Colors
.white,
),
),
],
),
],
),
),

Positioned(
top: 15,
right: 15,
child: CircleAvatar(
backgroundColor:
Colors.white,
child: IconButton(
icon: Icon(
(data["isFavorite"] ??
false)
? Icons
.favorite
: Icons
.favorite_border,
color:
Colors.red,
),
onPressed:
() async {
await FirebaseFirestore
.instance
.collection(
"stories")
.doc(
story.id)
.update({
"isFavorite":
!(data["isFavorite"] ??
false),
});
},
),
),
),
],
),

// ===========================
// Card Body
// ===========================

Padding(
padding:
const EdgeInsets.all(
16),
child: Column(
crossAxisAlignment:
CrossAxisAlignment
.start,
children: [                                // Place Name
Row(
children: [
const Icon(
Icons.location_on,
color: Colors.red,
),
const SizedBox(width: 6),
Expanded(
child: Text(
data["place"] ?? "",
style: const TextStyle(
fontSize: 22,
fontWeight: FontWeight.bold,
),
),
),
],
),

const SizedBox(height: 15),

// Description
Text(
data["description"] ?? "",
maxLines: 4,
overflow: TextOverflow.ellipsis,
style: TextStyle(
fontSize: 16,
color: Colors.grey.shade800,
height: 1.7,
),
),

const SizedBox(height: 18),

// Date & Rating
Row(
children: [
Container(
padding:
const EdgeInsets.symmetric(
horizontal: 12,
vertical: 6,
),
decoration: BoxDecoration(
color: Colors.blue.shade50,
borderRadius:
BorderRadius.circular(20),
),
child: Row(
children: [
const Icon(
Icons.calendar_today,
size: 16,
color: Colors.blue,
),
const SizedBox(width: 6),
Text(
data["date"] ?? "",
style: const TextStyle(
fontWeight:
FontWeight.w600,
),
),
],
),
),

const Spacer(),

Row(
children: List.generate(
5,
(index) => Icon(
index <
(data["rating"] ??
0)
? Icons.star
: Icons.star_border,
color: Colors.amber,
size: 20,
),
),
),
],
),

const SizedBox(height: 22),

const Text(
"Current Weather",
style: TextStyle(
fontSize: 17,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 10),

buildWeatherWidget(
data["place"] ?? "",
),

const SizedBox(height: 20),

// Google Maps Button
Container(
width: double.infinity,
decoration: BoxDecoration(
gradient:
const LinearGradient(
colors: [
Color(0xFF2196F3),
Color(0xFF1565C0),
],
),
borderRadius:
BorderRadius.circular(14),
),
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(
backgroundColor:
Colors.transparent,
foregroundColor:
Colors.white,
shadowColor:
Colors.transparent,
padding:
const EdgeInsets.symmetric(
vertical: 14,
),
),
onPressed: () {
openMap(
data["place"] ?? "",
);
},
icon: const Icon(Icons.map),
label: const Text(
"Open in Google Maps",
style: TextStyle(
fontWeight:
FontWeight.bold,
),
),
),
),

const SizedBox(height: 18),

// Edit & Delete Buttons
Row(
children: [
Expanded(
child:
OutlinedButton.icon(
icon: const Icon(
Icons.edit_outlined,
),
label:
const Text("Edit"),
style:
OutlinedButton
.styleFrom(
foregroundColor:
Colors.blue,
side: BorderSide(
color: Colors
.blue.shade300,
),
padding:
const EdgeInsets
.symmetric(
vertical: 13,
),
shape:
RoundedRectangleBorder(
borderRadius:
BorderRadius
.circular(
14,
),
),
),
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) =>
EditStoryScreen(
docId:
story.id,
story:
data,
),
),
);
},
),
),

const SizedBox(width: 12),

Expanded(
child:
ElevatedButton.icon(
icon: const Icon(
Icons
.delete_outline,
),
label: const Text(
"Delete"),
style:
ElevatedButton
.styleFrom(
backgroundColor:
Colors
.red.shade400,
foregroundColor:
Colors.white,
padding:
const EdgeInsets
.symmetric(
vertical: 13,
),
shape:
RoundedRectangleBorder(
borderRadius:
BorderRadius
.circular(
14,
),
),
),
onPressed:
() async {
final confirm =
await showDialog<
bool>(
context:
context,
builder:
(_) =>
AlertDialog(
title:
const Text(
"Delete Story",
),
content:
const Text(
"Are you sure you want to delete this travel story?",
),
actions: [
TextButton(
onPressed:
() {
Navigator.pop(
context,
false,
);
},
child:
const Text(
"Cancel",
),
),
ElevatedButton(
style:
ElevatedButton.styleFrom(
backgroundColor:
Colors.red,
),
onPressed:
() {
Navigator.pop(
context,
true,
);
},
child:
const Text(
"Delete",
),
),
],
),
);

if (confirm ==
true) {
await FirebaseFirestore
.instance
.collection(
"stories")
.doc(
story.id)
.delete();
}
},
),
),
],
),                              ],
),
),
],
),
);
},
);
},
),
),
],
),

  floatingActionButton: FloatingActionButton.extended(
    backgroundColor: Colors.blue,
    foregroundColor: Colors.white,
    tooltip: "Add Travel Story",
    icon: const Icon(Icons.add),
    label: const Text("Add Story"),
    elevation: 6,
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AddStoryScreen(),
        ),
      );
    },
  ),
);
}
}