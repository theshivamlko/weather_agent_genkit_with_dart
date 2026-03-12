import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class WeatherApiClient {
  static Future<Map<String,dynamic>> fetchCurrent(String query) async {

      const String _baseUrl = 'http://api.weatherapi.com/v1/current.json';

      final weatherApiKey = Platform.environment['WEATHER_API_KEY'];
      print(weatherApiKey);
      print(query);

    final uri = Uri.parse(
      _baseUrl,
    ).replace(queryParameters: {'key': weatherApiKey, 'q': query });

    final response = await http.get(uri);
    print(response.body);
    if (response.statusCode != 200) {
      throw Exception('Weather API request failed (${response.statusCode})');
    }

    final Map<String,dynamic> decoded = jsonDecode(response.body);

    return decoded;
  }
}
