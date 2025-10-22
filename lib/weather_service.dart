import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = "9d34a300020ed3b7e1d6262cd36d6f79"; // 🔑 replace with your actual OpenWeather API key

  Future<Map<String, dynamic>> getWeather(double lat, double lon) async {
    final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Failed to load weather");
    }
  }
}
