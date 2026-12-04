import 'dart:async';
import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/main.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/providers/weather_providers.dart';

const _fontDirectory = '/tmp/flutter-sdk/bin/cache/artifacts/material_fonts';

Future<ByteData> _fontData(String fileName) async {
  final bytes = await File('$_fontDirectory/$fileName').readAsBytes();
  return ByteData.sublistView(bytes);
}

Future<void> _loadFonts() async {
  final roboto = FontLoader('Roboto')
    ..addFont(_fontData('Roboto-Regular.ttf'))
    ..addFont(_fontData('Roboto-Medium.ttf'))
    ..addFont(_fontData('Roboto-Bold.ttf'));
  final materialIcons = FontLoader('MaterialIcons')
    ..addFont(_fontData('MaterialIcons-Regular.otf'));

  await Future.wait([roboto.load(), materialIcons.load()]);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('shows weather for the city that was selected', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weatherProvider.overrideWith((ref) async {
            final city = ref.watch(selectedCityProvider);
            return Weather(
              temperature: city.latitude,
              windSpeed: city.longitude.abs(),
            );
          }),
        ],
        child: const WeatherApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cairo'), findsNWidgets(2));
    expect(find.text('30.0 °C'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('London').last);
    await tester.pumpAndSettle();

    expect(find.text('London'), findsNWidgets(2));
    expect(find.text('51.5 °C'), findsOneWidget);
  });

  testWidgets('shows a friendly message when the request fails', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weatherProvider.overrideWith(
            (ref) => Future<Weather>.error(Exception('offline')),
          ),
        ],
        child: const WeatherApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Could not load the weather.\nCheck your internet connection.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('shows a loading indicator while the request is pending', (
    tester,
  ) async {
    final pendingWeather = Completer<Weather>();
    await tester.binding.setSurfaceSize(const Size(430, 850));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weatherProvider.overrideWith((ref) => pendingWeather.future),
        ],
        child: const WeatherApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await expectLater(
      find.byType(WeatherApp),
      matchesGoldenFile('screenshots/weather-loading.png'),
    );

    pendingWeather.complete(const Weather(temperature: 22.4, windSpeed: 11.2));
    await tester.pumpAndSettle();
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('shows live weather data on screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 850));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weatherProvider.overrideWith(
            (ref) async => const Weather(temperature: 22.4, windSpeed: 11.2),
          ),
        ],
        child: const WeatherApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('22.4 °C'), findsOneWidget);
    expect(find.text('Wind 11.2 km/h'), findsOneWidget);
    await expectLater(
      find.byType(WeatherApp),
      matchesGoldenFile('screenshots/weather-data.png'),
    );
    await tester.binding.setSurfaceSize(null);
  });
}
