import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = "466ca2fd8128bc55edf46e84124b5034";
  final String baseUrl = "https://api.openweathermap.org/data/2.5";

  // Helper method to construct URL for current weather
  String _currentUrl(String cityOrCoords) {
    if (cityOrCoords.contains(',')) {
      final parts = cityOrCoords.split(',');
      final lat = parts[0].trim();
      final lon = parts[1].trim();
      return "$baseUrl/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=ar";
    } else {
      return "$baseUrl/weather?q=${Uri.encodeComponent(cityOrCoords)}&appid=$apiKey&units=metric&lang=ar";
    }
  }
  // Helper method to construct URL for five days forecast
  String _forecastUrl(String cityOrCoords) {
    if (cityOrCoords.contains(',')) {
      final parts = cityOrCoords.split(',');
      final lat = parts[0].trim();
      final lon = parts[1].trim();
      return "$baseUrl/forecast?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=ar";
    } else {
      return "$baseUrl/forecast?q=${Uri.encodeComponent(cityOrCoords)}&appid=$apiKey&units=metric&lang=ar";
    }
  }
 //get current weather
  Future<Map<String, dynamic>> getCurrentWeather(String cityOrCoords) async {
    final url = _currentUrl(cityOrCoords);
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception("فشل في جلب بيانات الطقس: ${response.statusCode}");
  }
//get five days forecast
  Future<Map<String, dynamic>> getFiveDaysForecast(String cityOrCoords) async {
    final url = _forecastUrl(cityOrCoords);
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception("فشل في جلب توقعات الطقس: ${response.statusCode}");
  }
}