import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  Future<Weather> fetchWeather(double lat, double lng) async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$lat&longitude=$lng&current_weather=true',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Weather error ${response.statusCode}');
    }

    return Weather.fromJson(jsonDecode(response.body));
  }
}