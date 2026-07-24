import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  // Replace this with your OpenWeather API key
  static const String apiKey = "0d6fd3476af2b83417a4dee03fbd347e";

  Future<Map<String, dynamic>?> getWeather(String city) async {
    try {
      final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric",
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print("Weather Error: $e");
    }

    return null;
  }
}