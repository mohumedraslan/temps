import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weather_app/models/city.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/repo/weather_repo.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();
  ref.onDispose(dio.close);
  return dio;
});

final weatherRepoProvider = Provider<WeatherRepo>((ref) {
  return WeatherRepo(ref.watch(dioProvider));
});

class CityNotifier extends Notifier<City> {
  @override
  City build() => City.cairo;

  void selectCity(City city) {
    state = city;
  }
}

final selectedCityProvider = NotifierProvider<CityNotifier, City>(
  CityNotifier.new,
);

final weatherProvider = FutureProvider<Weather>((ref) async {
  final city = ref.watch(selectedCityProvider);
  final repo = ref.watch(weatherRepoProvider);
  return repo.getWeather(city.latitude, city.longitude);
});
