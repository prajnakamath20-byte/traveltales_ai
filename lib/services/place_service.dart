import 'dart:convert';
import 'package:http/http.dart' as http;

class PlaceService {
  static const String apiKey = "97c0804128564375b8e9a0126dcbe7f6";

  Future<List<String>> searchPlaces(String query) async {
    if (query.isEmpty) return [];

    final url = Uri.parse(
      "https://api.geoapify.com/v1/geocode/autocomplete"
          "?text=$query"
          "&limit=5"
          "&apiKey=$apiKey",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return (data["features"] as List)
          .map((e) => e["properties"]["formatted"].toString())
          .toList();
    }

    return [];
  }
}