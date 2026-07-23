import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../datasources/weather_api_client.dart';
import '../models/weather.dart';

class WeatherRepository {
  final WeatherApiClient apiClient;
  static const String _cacheKey = 'CACHED_WEATHER';

  WeatherRepository({required this.apiClient});

  Future<Weather> getWeather(String cityName) async {
    try {
      final weather = await apiClient.fetchWeather(cityName);
      await _cacheWeather(weather);
      return weather;
    } on NoConnectionException {
      // If offline, check if there's cached data matching the query, or just return the last cached weather
      final cachedWeather = await getCachedWeather();
      if (cachedWeather != null && cachedWeather.cityName.toLowerCase() == cityName.toLowerCase()) {
        return cachedWeather;
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _cacheWeather(Weather weather) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(weather.toJson());
    await prefs.setString(_cacheKey, jsonString);
  }

  Future<Weather?> getCachedWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_cacheKey);
    if (jsonString != null) {
      try {
        final Map<String, dynamic> jsonMap = jsonDecode(jsonString);
        return Weather.fromJson(jsonMap);
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}
