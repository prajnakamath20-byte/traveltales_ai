import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DashboardScreen extends StatelessWidget {
const DashboardScreen({super.key});

@override
Widget build(BuildContext context) {
final user = FirebaseAuth.instance.currentUser!;
final String userId = user.uid;

return Scaffold(
backgroundColor: Colors.grey.shade100,

appBar: AppBar(
elevation: 0,
centerTitle: true,
backgroundColor: Colors.green,
foregroundColor: Colors.white,
title: const Text(
"Travel Analytics",
style: TextStyle(
fontWeight: FontWeight.bold,
),
),
),

body: StreamBuilder<QuerySnapshot>(
stream: FirebaseFirestore.instance
.collection("stories")
.where("userId", isEqualTo: userId)
.snapshots(),
builder: (context, snapshot) {
if (snapshot.connectionState ==
ConnectionState.waiting) {
return const Center(
child: CircularProgressIndicator(),
);
}

if (!snapshot.hasData) {
return const Center(
child: Text("No Data Available"),
);
}

final stories = snapshot.data!.docs;

int totalTrips = stories.length;
int favoriteTrips = 0;
double totalRating = 0;

String highestRatedPlace = "N/A";
double highestRating = 0;

String latestTrip = "N/A";
Timestamp? latestTimestamp;

for (var story in stories) {
final data =
story.data() as Map<String, dynamic>;

if (data["isFavorite"] == true) {
favoriteTrips++;
}

double rating = double.tryParse(
data["rating"].toString()) ??
0;

totalRating += rating;

if (rating > highestRating) {
highestRating = rating;
highestRatedPlace =
data["place"] ?? "N/A";
}

if (data["createdAt"] != null) {
Timestamp time = data["createdAt"];

if (latestTimestamp == null ||
time.compareTo(
latestTimestamp!) >
0) {
latestTimestamp = time;
latestTrip =
data["place"] ?? "N/A";
}
}
}

double averageRating =
totalTrips == 0
? 0
: totalRating / totalTrips;

return SingleChildScrollView(
padding: const EdgeInsets.all(20),
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [

Container(
width: double.infinity,
padding:
const EdgeInsets.all(24),
decoration: BoxDecoration(
gradient:
const LinearGradient(
colors: [
Color(0xFF2E7D32),
Color(0xFF66BB6A),
],
),
borderRadius:
BorderRadius.circular(24),
),
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [

const Row(
children: [

Icon(
Icons.analytics,
color: Colors.white,
size: 34,
),

SizedBox(width: 12),

Text(
"Travel Dashboard",
style: TextStyle(
color: Colors.white,
fontSize: 24,
fontWeight:
FontWeight.bold,
),
),
],
),

const SizedBox(height: 15),

Text(
"Welcome back,\n${user.email}",
style: const TextStyle(
color: Colors.white70,
fontSize: 15,
height: 1.5,
),
),
],
),
),

const SizedBox(height: 30),

const Text(
"Travel Statistics",
style: TextStyle(
fontSize: 22,
fontWeight:
FontWeight.bold,
),
),

const SizedBox(height: 18),                GridView.count(
shrinkWrap: true,
physics:
const NeverScrollableScrollPhysics(),
crossAxisCount: 2,
crossAxisSpacing: 16,
mainAxisSpacing: 16,

// Increased card height to prevent overflow
childAspectRatio: 0.80,

children: [
dashboardCard(
Icons.travel_explore,
"Trips",
totalTrips.toString(),
Colors.blue,
),

dashboardCard(
Icons.favorite,
"Favorites",
favoriteTrips.toString(),
Colors.red,
),

dashboardCard(
Icons.star,
"Avg Rating",
averageRating.toStringAsFixed(1),
Colors.amber,
),

dashboardCard(
Icons.emoji_events,
"Best Place",
highestRatedPlace,
Colors.orange,
),

dashboardCard(
Icons.history,
"Latest Trip",
latestTrip,
Colors.green,
),

dashboardCard(
Icons.workspace_premium,
"Highest Rating",
highestRating == 0
? "N/A"
: highestRating.toStringAsFixed(1),
Colors.deepPurple,
),
],
),

const SizedBox(height: 30),

Card(
elevation: 5,
shape: RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(20),
),
child: Padding(
padding:
const EdgeInsets.all(20),
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [

const Row(
children: [

Icon(
Icons.insights,
color: Colors.green,
),

SizedBox(width: 10),

Text(
"Travel Summary",
style: TextStyle(
fontSize: 20,
fontWeight:
FontWeight.bold,
),
),
],
),

const SizedBox(height: 18),                        Text(
"• Total Trips: $totalTrips",
style: const TextStyle(
fontSize: 16,
height: 1.6,
),
),

Text(
"• Favorite Trips: $favoriteTrips",
style: const TextStyle(
fontSize: 16,
height: 1.6,
),
),

Text(
"• Average Rating: ${averageRating.toStringAsFixed(1)} ⭐",
style: const TextStyle(
fontSize: 16,
height: 1.6,
),
),

Text(
"• Best Destination: $highestRatedPlace",
style: const TextStyle(
fontSize: 16,
height: 1.6,
),
),

Text(
"• Latest Trip: $latestTrip",
style: const TextStyle(
fontSize: 16,
height: 1.6,
),
),
],
),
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
Widget dashboardCard(
    IconData icon,
    String title,
    String value,
    Color color,
    ) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color.withOpacity(0.12),
          Colors.white,
        ],
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.15),
          blurRadius: 10,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color.withOpacity(0.15),
            child: Icon(
              icon,
              color: color,
              size: 26,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: value.length > 15 ? 16 : 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
}