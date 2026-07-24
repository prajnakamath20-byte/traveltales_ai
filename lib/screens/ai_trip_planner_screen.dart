import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/gemini_service.dart';
import '../services/place_service.dart';

class AITripPlannerScreen extends StatefulWidget {
  const AITripPlannerScreen({super.key});

  @override
  State<AITripPlannerScreen> createState() =>
      _AITripPlannerScreenState();
}

class _AITripPlannerScreenState
    extends State<AITripPlannerScreen> {

final GeminiService geminiService =
GeminiService();

final PlaceService placeService =
PlaceService();

final TextEditingController
destinationController =
TextEditingController();

final TextEditingController
daysController =
TextEditingController();

List<String> suggestions = [];

String tripPlan = "";

bool isLoading = false;

Future<void> generatePlan() async {

if (destinationController.text.trim().isEmpty ||
daysController.text.trim().isEmpty) {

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
isLoading = true;
tripPlan = "";
});

try {

final result =
await geminiService.generateTripPlan(
destinationController.text.trim(),
int.parse(
daysController.text.trim(),
),
);

setState(() {

tripPlan = result
.replaceAll("<unk>", "")
.replaceAll("**", "")
.replaceAll("#", "")
.replaceAll("```", "")
.trim();

isLoading = false;
});

} catch (e) {

setState(() {

isLoading = false;

tripPlan = "❌ Error\n\n$e";
});
}
}

Future<void> searchDestination(
String value) async {

if (value.isEmpty) {

setState(() {
suggestions = [];
});

return;
}

final results =
await placeService.searchPlaces(value);

setState(() {

suggestions = results;
});
}  @override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
elevation: 0,
backgroundColor: Colors.blue,
foregroundColor: Colors.white,
centerTitle: true,
title: const Text(
"AI Trip Planner",
style: TextStyle(
fontWeight: FontWeight.bold,
),
),
),

body: SingleChildScrollView(
padding: const EdgeInsets.all(20),
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [

// AI Banner
Container(
width: double.infinity,
padding: const EdgeInsets.all(22),
decoration: BoxDecoration(
gradient: const LinearGradient(
colors: [
Color(0xFF1976D2),
Color(0xFF42A5F5),
],
),
borderRadius:
BorderRadius.circular(20),
),
child: const Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [

Row(
children: [

Icon(
Icons.auto_awesome,
color: Colors.white,
size: 32,
),

SizedBox(width: 10),

Text(
"AI Travel Planner",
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
"Generate a personalized travel itinerary in seconds using AI.",
style: TextStyle(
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
"Destination",
style: TextStyle(
fontSize: 18,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 10),

TextField(
controller:
destinationController,
onChanged: searchDestination,
decoration: InputDecoration(
hintText:
"Search destination...",
filled: true,
fillColor:
Colors.grey.shade100,
prefixIcon: const Icon(
Icons.location_on,
color: Colors.red,
),
border: OutlineInputBorder(
borderRadius:
BorderRadius.circular(
15),
borderSide:
BorderSide.none,
),
),
),

if (suggestions.isNotEmpty)
Card(
margin:
const EdgeInsets.only(
top: 10),
elevation: 3,
shape:
RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(
15),
),
child: ListView.builder(
shrinkWrap: true,
physics:
const NeverScrollableScrollPhysics(),
itemCount:
suggestions.length,
itemBuilder:
(context, index) {
return ListTile(
leading: const Icon(
Icons.location_on,
color: Colors.red,
),
title: Text(
suggestions[index],
),
onTap: () {
destinationController
.text =
suggestions[
index];

setState(() {
suggestions.clear();
});
},
);
},
),
),

const SizedBox(height: 25),

const Text(
"Number of Days",
style: TextStyle(
fontSize: 18,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 10),

TextField(
controller: daysController,
keyboardType:
TextInputType.number,
inputFormatters: [
FilteringTextInputFormatter
.digitsOnly,
],
decoration: InputDecoration(
hintText:
"Example: 3",
filled: true,
fillColor:
Colors.grey.shade100,
prefixIcon: const Icon(
Icons.calendar_today,
color: Colors.blue,
),
border: OutlineInputBorder(
borderRadius:
BorderRadius.circular(
15),
borderSide:
BorderSide.none,
),
),
),

const SizedBox(height: 30),

SizedBox(
width: double.infinity,
height: 58,
child: ElevatedButton.icon(
onPressed: isLoading
? null
: generatePlan,
icon: const Icon(
Icons.auto_awesome,
),
label: const Text(
"Generate AI Trip Plan",
style: TextStyle(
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
shape:
RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(
15),
),
),
),
),

const SizedBox(height: 30),            if (isLoading)
    const Padding(
      padding: EdgeInsets.symmetric(
        vertical: 40,
      ),
      child: Center(
        child: Column(
          children: [

            CircularProgressIndicator(),

            SizedBox(height: 20),

            Text(
              "AI is creating your perfect itinerary...",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    ),

  if (!isLoading && tripPlan.isNotEmpty)
    Card(
      elevation: 8,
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

            Row(
              children: [
                const Icon(
                  Icons.auto_awesome,
                  color: Colors.blue,
                  size: 28,
                ),

                const SizedBox(width: 10),

                const Expanded(
                  child: Text(
                    "AI Generated Itinerary",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: 30),

            SelectableText(
              tripPlan,
              style: const TextStyle(
                fontSize: 16,
                height: 1.8,
              ),
            ),

            const SizedBox(height: 25),

            Row(
              children: [

                Expanded(
                  child:
                  OutlinedButton.icon(
                    icon: const Icon(
                      Icons.copy,
                    ),
                    label: const Text(
                      "Copy",
                    ),
                    style:
                    OutlinedButton
                        .styleFrom(
                      foregroundColor:
                      Colors.blue,
                      side:
                      const BorderSide(
                        color:
                        Colors.blue,
                      ),
                      padding:
                      const EdgeInsets
                          .symmetric(
                        vertical: 14,
                      ),
                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius
                            .circular(
                          15,
                        ),
                      ),
                    ),
                    onPressed: () async {
                      await Clipboard
                          .setData(
                        ClipboardData(
                          text: tripPlan,
                        ),
                      );

                      if (context
                          .mounted) {
                        ScaffoldMessenger
                            .of(
                            context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Trip copied to clipboard",
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child:
                  ElevatedButton.icon(
                    icon: const Icon(
                      Icons.refresh,
                    ),
                    label: const Text(
                      "Regenerate",
                    ),
                    style:
                    ElevatedButton
                        .styleFrom(
                      backgroundColor:
                      Colors.blue,
                      foregroundColor:
                      Colors.white,
                      padding:
                      const EdgeInsets
                          .symmetric(
                        vertical: 14,
                      ),
                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius
                            .circular(
                          15,
                        ),
                      ),
                    ),
                    onPressed:
                    generatePlan,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
],
),
),
);
}

@override
void dispose() {
  destinationController.dispose();
  daysController.dispose();
  super.dispose();
}
}