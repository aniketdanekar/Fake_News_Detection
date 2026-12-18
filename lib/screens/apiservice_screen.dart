import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://localhost:8080"; // FastAPI URL

  static Future<Map<String, dynamic>> predictNews(String newsText) async {
    final response = await http.post(
      Uri.parse("$baseUrl/predict/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"text": newsText}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception("Failed to get prediction (${response.statusCode})");
    }
  }
}
