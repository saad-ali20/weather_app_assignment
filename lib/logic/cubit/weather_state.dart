import '../../data/models/weather.dart';

enum WeatherErrorType {
  cityNotFound,
  noConnection,
  serverError,
}

abstract class WeatherState {}

class WeatherInitial extends WeatherState {}

class WeatherLoading extends WeatherState {}

class WeatherLoaded extends WeatherState {
  final Weather weather;
  final bool isFromCache;

  WeatherLoaded({
    required this.weather,
    this.isFromCache = false,
  });
}

class WeatherError extends WeatherState {
  final String message;
  final WeatherErrorType errorType;

  WeatherError({
    required this.message,
    required this.errorType,
  });
}
