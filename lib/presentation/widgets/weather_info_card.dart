import 'package:flutter/material.dart';
import '../../data/models/weather.dart';
import '../../core/theme/app_theme.dart';

class WeatherInfoCard extends StatelessWidget {
  final Weather weather;

  const WeatherInfoCard({super.key, required this.weather});

  // Helper to get visual theme properties based on weather description/code
  _WeatherTheme _getWeatherTheme(String condition, bool isDark) {
    final cond = condition.toLowerCase();

    if (cond.contains('sunny') || cond.contains('clear')) {
      return _WeatherTheme(
        icon: Icons.wb_sunny_rounded,
        iconColor: AppColors.yellow,
        gradient: const LinearGradient(
          colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      );
    } else if (cond.contains('cloudy') ||
        cond.contains('overcast') ||
        cond.contains('mist') ||
        cond.contains('fog')) {
      return _WeatherTheme(
        icon: Icons.cloud_rounded,
        iconColor: Colors.white.withValues(alpha: 0.9),
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF37474F), const Color(0xFF263238)]
              : [const Color(0xFF546E7A), const Color(0xFF78909C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      );
    } else if (cond.contains('rain') ||
        cond.contains('drizzle') ||
        cond.contains('shower')) {
      return _WeatherTheme(
        icon: Icons.water_drop_rounded,
        iconColor: const Color(0xFF90CAF9),
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1F2937), const Color(0xFF111827)]
              : [const Color(0xFF455A64), const Color(0xFF546E7A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      );
    } else if (cond.contains('thunder') || cond.contains('storm')) {
      return _WeatherTheme(
        icon: Icons.thunderstorm_rounded,
        iconColor: const Color(0xFFFFD54F),
        gradient: const LinearGradient(
          colors: [Color(0xFF1F1C2C), Color(0xFF928DAB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      );
    } else if (cond.contains('snow') ||
        cond.contains('sleet') ||
        cond.contains('ice') ||
        cond.contains('hail')) {
      return _WeatherTheme(
        icon: Icons.ac_unit_rounded,
        iconColor: const Color(0xFFE0F7FA),
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF2C3E50), const Color(0xFF3498DB)]
              : [const Color(0xFF74b9ff), const Color(0xFFa1c4fd)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      );
    }

    // Default Fallback
    return _WeatherTheme(
      icon: Icons.filter_drama_rounded,
      iconColor: Colors.white,
      gradient: const LinearGradient(
        colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = _getWeatherTheme(weather.conditionText, isDark);

    return Container(
      decoration: BoxDecoration(
        gradient: theme.gradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: theme.gradient.colors.first.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // Glassmorphic background texture effect (decorative circle)
            Positioned(
              right: -30,
              top: -30,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Location name + options menu icon
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${weather.cityName}, ${weather.country}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(Icons.more_horiz, color: Colors.white),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Middle Row: Weather icon + Temperature & Description
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Weather condition icon
                      Icon(
                        theme.icon,
                        size: 80,
                        color: theme.iconColor,
                      ),
                      // Temperature and description text
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${weather.tempC.round()}°C',
                            style: const TextStyle(
                              fontSize: 52,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            weather.conditionText,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Bottom panel: Quick-stats row (Feels like, Humidity, Wind)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _CardMiniDetail(
                          icon: Icons.thermostat,
                          label: 'Feels like',
                          value: '${weather.feelsLikeC.round()}°',
                        ),
                        _CardMiniDetail(
                          icon: Icons.water_drop,
                          label: 'Humidity',
                          value: '${weather.humidity}%',
                        ),
                        _CardMiniDetail(
                          icon: Icons.air,
                          label: 'Wind',
                          value: '${weather.windKph.round()} km/h',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherTheme {
  final IconData icon;
  final Color iconColor;
  final LinearGradient gradient;

  _WeatherTheme({
    required this.icon,
    required this.iconColor,
    required this.gradient,
  });
}

/// A small detail column shown inside the bottom strip of the weather card.
class _CardMiniDetail extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _CardMiniDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white70, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
