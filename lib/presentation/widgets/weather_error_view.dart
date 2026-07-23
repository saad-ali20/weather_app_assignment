import 'package:flutter/material.dart';
import '../../logic/cubit/weather_state.dart';

/// Displays one of three distinct error screens:
/// 1. City Not Found
/// 2. No Internet Connection
/// 3. Something Went Wrong (API / server error)
class WeatherErrorView extends StatelessWidget {
  final WeatherErrorType errorType;
  final String message;
  final VoidCallback? onRetry;

  const WeatherErrorView({
    super.key,
    required this.errorType,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final String title;
    final String subtitle;
    final Color iconColor;

    switch (errorType) {
      case WeatherErrorType.cityNotFound:
        icon = Icons.help_center_outlined;
        title = 'City not found';
        subtitle = 'Please try again with a valid city name.';
        iconColor = const Color(0xFFF44336);
        break;
      case WeatherErrorType.noConnection:
        icon = Icons.wifi_off_rounded;
        title = 'No internet connection';
        subtitle =
            'Please check your connection and try again.';
        iconColor = Colors.grey.shade600;
        break;
      case WeatherErrorType.serverError:
        icon = Icons.warning_amber_rounded;
        title = 'Something went wrong';
        subtitle = 'Please try again later.';
        iconColor = const Color(0xFFF44336);
        break;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Error icon with translucent circle background
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 80, color: iconColor),
            ),
            const SizedBox(height: 24),
            // Error title
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            // Error subtitle
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            // Optional retry button
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: errorType == WeatherErrorType.noConnection
                      ? const Color(0xFF1976D2)
                      : iconColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
