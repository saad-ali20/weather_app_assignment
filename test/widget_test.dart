import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app_assignment/main.dart';
import 'package:weather_app_assignment/data/repositories/weather_repository.dart';
import 'package:weather_app_assignment/data/datasources/weather_api_client.dart';

void main() {
  testWidgets('Weather App smoke test', (WidgetTester tester) async {
    final apiClient = WeatherApiClient();
    final repository = WeatherRepository(apiClient: apiClient);

    await tester.pumpWidget(MyApp(weatherRepository: repository));

    // Verify that "Weather App" text is found on the screen (one in app bar, one in content)
    expect(find.text('Weather App'), findsNWidgets(2));
  });
}
