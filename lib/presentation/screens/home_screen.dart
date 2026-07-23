import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive_layout.dart';
import '../../logic/cubit/weather_cubit.dart';
import '../../logic/cubit/weather_state.dart';
import '../widgets/weather_info_card.dart';
import '../widgets/weather_detail_tile.dart';
import '../widgets/weather_loading_view.dart';
import '../widgets/weather_error_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchPressed() {
    final query = _searchController.text.trim();
    context.read<WeatherCubit>().fetchWeather(query);
    // Dismiss keyboard after search
    FocusScope.of(context).unfocus();
  }

  String _getUvRating(double uv) {
    if (uv <= 2) return '${uv.toStringAsFixed(1)} (Low)';
    if (uv <= 5) return '${uv.toStringAsFixed(1)} (Moderate)';
    if (uv <= 7) return '${uv.toStringAsFixed(1)} (High)';
    if (uv <= 10) return '${uv.toStringAsFixed(1)} (Very High)';
    return '${uv.toStringAsFixed(1)} (Extreme)';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Weather App',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: BlocBuilder<WeatherCubit, WeatherState>(
          builder: (context, state) {
            return Column(
              children: [
              
                if (state is! WeatherInitial)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: _buildSearchBox(context),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: state is WeatherInitial
                        ? EdgeInsets.zero
                        : const EdgeInsets.all(16.0),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (child, animation) =>
                          FadeTransition(opacity: animation, child: child),
                      child: _buildStateContent(context, state),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The search text field + Search button
  Widget _buildSearchBox(BuildContext context) {
    return Column(
      children: [
        StatefulBuilder(
          builder: (context, setSearchState) => TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Enter city name',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setSearchState(() {});
                      },
                    )
                  : null,
            ),
            onChanged: (_) => setSearchState(() {}),
            onSubmitted: (_) => _onSearchPressed(),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _onSearchPressed,
            icon: const Icon(Icons.search),
            label: const Text('Search'),
          ),
        ),
      ],
    );
  }

  /// Switches between the different state views
  Widget _buildStateContent(BuildContext context, WeatherState state) {
    if (state is WeatherInitial) {
      return _buildInitialView(context);
    }
    if (state is WeatherLoading) {
      return const WeatherLoadingView();
    }
    if (state is WeatherLoaded) {
      return _buildLoadedView(context, state);
    }
    if (state is WeatherError) {
      return WeatherErrorView(
        key: ValueKey(state.errorType),
        errorType: state.errorType,
        message: state.message,
        onRetry: () {
          final query = _searchController.text.trim();
          context.read<WeatherCubit>().fetchWeather(
              query.isNotEmpty ? query : 'Cairo');
        },
      );
    }
    return const SizedBox.shrink();
  }

  /// Landing / welcome screen shown on first launch
  Widget _buildInitialView(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 24),
                // Illustration: sun + cloud
                SizedBox(
                  width: 160,
                  height: 160,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Background glow circle
                      Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.06),
                          shape: BoxShape.circle,
                        ),
                      ),
                      // Sun icon
                      Positioned(
                        top: 18,
                        right: 18,
                        child: Icon(
                          Icons.wb_sunny_rounded,
                          size: 78,
                          color: AppColors.yellow,
                        ),
                      ),
                      // Cloud icon
                      Positioned(
                        bottom: 18,
                        left: 14,
                        child: Icon(
                          Icons.cloud_rounded,
                          size: 88,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Weather App',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Check the current weather in your city',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                _buildSearchBox(context),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
        // Decorative grassy hills at bottom of landing view — full width
        ClipPath(
          clipper: _GrassClipper(),
          child: Container(
            width: double.infinity,
            height: 130,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Weather dashboard shown when data has been loaded successfully
  Widget _buildLoadedView(BuildContext context, WeatherLoaded state) {
    final weather = state.weather;

    // Offline cache banner
    Widget? cacheBanner;
    if (state.isFromCache) {
      cacheBanner = Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.amber.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: Colors.amber.withValues(alpha: 0.4), width: 1),
        ),
        child: Row(
          children: [
            const Icon(Icons.offline_bolt_rounded,
                color: Colors.amber, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Showing cached data (last known weather)',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.amber.shade800,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
      );
    }

    // The 4 detail tiles
    final detailWidgets = [
      WeatherDetailTile(
        icon: Icons.compress_rounded,
        label: 'Pressure',
        value: '${weather.pressureMb.round()} hPa',
        iconColor: Colors.deepPurple,
      ),
      WeatherDetailTile(
        icon: Icons.visibility_rounded,
        label: 'Visibility',
        value: '${weather.visibilityKm.round()} km',
        iconColor: Colors.teal,
      ),
      WeatherDetailTile(
        icon: Icons.light_mode_rounded,
        label: 'UV Index',
        value: _getUvRating(weather.uv),
        iconColor: AppColors.yellow,
      ),
      WeatherDetailTile(
        icon: Icons.schedule_rounded,
        label: 'Last Updated',
        // Show only the time portion (e.g. "11:00")
        value: weather.lastUpdated.contains(' ')
            ? weather.lastUpdated.split(' ').last
            : weather.lastUpdated,
        iconColor: Colors.blueGrey,
      ),
    ];

    // Mobile layout: card stacked above detail list
    final mobileLayout = Column(
      key: const ValueKey('mobile'),
      children: [
        if (cacheBanner != null) cacheBanner,
        WeatherInfoCard(weather: weather),
        const SizedBox(height: 24),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: detailWidgets.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => detailWidgets[i],
        ),
      ],
    );

    // Desktop / tablet layout: card left, detail grid right
    final wideLayout = Column(
      key: const ValueKey('desktop'),
      children: [
        if (cacheBanner != null) cacheBanner,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: WeatherInfoCard(weather: weather),
            ),
            const SizedBox(width: 24),
            Expanded(
              flex: 6,
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 2.2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: detailWidgets,
              ),
            ),
          ],
        ),
      ],
    );

    return ResponsiveLayout(
      mobile: mobileLayout,
      desktop: wideLayout,
    );
  }
}

/// Custom clipper to draw the grassy hill shape on the initial screen.
class _GrassClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, 40);
    path.quadraticBezierTo(
        size.width * 0.75, 0, size.width * 0.5, 30);
    path.quadraticBezierTo(
        size.width * 0.25, 60, 0, 40);
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
