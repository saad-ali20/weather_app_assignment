import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/weather_api_client.dart';
import '../../data/repositories/weather_repository.dart';
import 'weather_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  final WeatherRepository repository;

  WeatherCubit({required this.repository}) : super(WeatherInitial());

  Future<void> fetchWeather(String cityName) async {
    if (cityName.trim().isEmpty) {
      emit(WeatherError(
        message: 'Please enter a city name.',
        errorType: WeatherErrorType.cityNotFound,
      ));
      return;
    }

    emit(WeatherLoading());

    try {
      final weather = await repository.getWeather(cityName);
      emit(WeatherLoaded(weather: weather, isFromCache: false));
    } on CityNotFoundException catch (e) {
      emit(WeatherError(
        message: e.message,
        errorType: WeatherErrorType.cityNotFound,
      ));
    } on NoConnectionException catch (e) {
      // Check if we have any cached data at all, even if it is not matching the query,
      // so the user still has something to see, or if we should just show the offline screen.
      final cachedWeather = await repository.getCachedWeather();
      if (cachedWeather != null && cachedWeather.cityName.toLowerCase() == cityName.toLowerCase()) {
        emit(WeatherLoaded(weather: cachedWeather, isFromCache: true));
      } else {
        emit(WeatherError(
          message: e.message,
          errorType: WeatherErrorType.noConnection,
        ));
      }
    } on ServerException catch (e) {
      emit(WeatherError(
        message: e.message,
        errorType: WeatherErrorType.serverError,
      ));
    } catch (_) {
      emit(WeatherError(
        message: 'Something went wrong. Please try again later.',
        errorType: WeatherErrorType.serverError,
      ));
    }
  }

  Future<void> loadCachedWeather() async {
    try {
      final cachedWeather = await repository.getCachedWeather();
      if (cachedWeather != null) {
        emit(WeatherLoaded(weather: cachedWeather, isFromCache: true));
      }
    } catch (_) {
      // Keep state as Initial
    }
  }
}
