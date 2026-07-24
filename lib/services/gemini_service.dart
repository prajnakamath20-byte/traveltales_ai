import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  // Paste your OpenRouter API key here
  static const String apiKey = "YOUR_OPENROUTER_API_KEY";

  static const String apiUrl =
      "https://openrouter.ai/api/v1/chat/completions";

  Future<String> generateTripPlan(String destination, int days) async {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        "Authorization": "Bearer $apiKey",
        "Content-Type": "application/json",
        "HTTP-Referer": "https://traveltales.ai",
        "X-Title": "TravelTales AI",
      },
      body: jsonEncode({
        "model": "openrouter/free",
        "messages": [
          {
            "role": "system",
            "content":
            "You are a professional travel planner. Create beautiful travel itineraries."
          },
          {
            "role": "user",
            "content":
            "Create a detailed $days-day travel itinerary for $destination. Include:\n\n"
                "1. Places to visit\n"
                "2. Morning, afternoon and evening plan\n"
                "3. Famous food to try\n"
                "4. Approximate budget\n"
                "5. Travel tips\n"
                "6. Best time to visit\n"
                "Format the response neatly with headings."
          }
        ]
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["choices"][0]["message"]["content"];
    } else {
      throw Exception(
        "Error ${response.statusCode}\n${response.body}",
      );
    }
  }
}