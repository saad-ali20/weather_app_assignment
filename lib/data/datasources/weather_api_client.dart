import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class CityNotFoundException implements Exception {
  final String message;
  CityNotFoundException([this.message = 'City not found. Please try again.']);
  @override
  String toString() => message;
}

class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'Something went wrong. Please try again later.']);
  @override
  String toString() => message;
}

class NoConnectionException implements Exception {
  final String message;
  NoConnectionException([this.message = 'No internet connection. Please check your connection and try again.']);
  @override
  String toString() => message;
}

class WeatherApiClient {
  final http.Client _httpClient;
  static const String _baseUrl = 'https://api.weatherapi.com/v1/current.json';
  static const String _apiKey = '6f27a7b9512c4882a45162444252101';

  WeatherApiClient({http.Client? httpClient}) : _httpClient = httpClient ?? http.Client();

  Future<Weather> fetchWeather(String cityName) async {
    final cleanCityName = Uri.encodeComponent(cityName.trim());
    final url = '$_baseUrl?key=$_apiKey&q=$cleanCityName';

    try {
      final response = await _httpClient.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        return Weather.fromJson(jsonResponse);
      } else if (response.statusCode == 400) {
        // Typically code 1006 in weatherapi means location not found
        throw CityNotFoundException();
      } else {
        throw ServerException();
      }
    } on SocketException {
      throw NoConnectionException();
    } on CityNotFoundException {
      rethrow;
    } catch (_) {
      throw ServerException();
    }
  }
}
