// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weather_app/models/city.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/providers/weather_providers.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(selectedCityProvider);
    final weather = ref.watch(weatherProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(weatherProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                city.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Center(
                child: DropdownButton<String>(
                  value: city.name,
                  items: [
                    for (final item in City.cities)
                      DropdownMenuItem(
                        value: item.name,
                        child: Text(item.name),
                      ),
                  ],
                  onChanged: (name) {
                    if (name == null) return;
                    final selected =
                        City.cities.firstWhere((item) => item.name == name);
                    ref
                        .read(selectedCityProvider.notifier)
                        .selectCity(selected);
                  },
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Center(
                  child: weather.when(
                    loading: () => const CircularProgressIndicator(),
                    data: (value) => _WeatherDetails(
                      weather: value,
                      primaryColor: colors.primary,
                    ),
                    error: (error, stackTrace) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Could not load the weather.\nCheck your internet connection.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.error),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => ref.invalidate(weatherProvider),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeatherDetails extends StatelessWidget {
  const _WeatherDetails({
    required this.weather,
    required this.primaryColor,
  });

  final Weather weather;
  final Color primaryColor;

  @override
  Widget build(BuildContext context) {
    final temperatureIcon = weather.temperature >= 30
        ? Icons.wb_sunny_outlined
        : weather.temperature >= 15
            ? Icons.cloud_outlined
            : Icons.ac_unit;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(temperatureIcon, size: 72, color: primaryColor),
        const SizedBox(height: 12),
        Text(
          '${weather.temperature.toStringAsFixed(1)} °C',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Text(
          'Wind ${weather.windSpeed.toStringAsFixed(1)} km/h',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}
