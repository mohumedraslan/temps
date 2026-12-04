import 'package:dio/dio.dart';
import 'package:weather_app/models/weather.dart';

class WeatherRepo {
  const WeatherRepo(this.dio);

  final Dio dio;

  Future<Weather> getWeather(double latitude, double longitude) async {
    final response = await dio.get<Map<String, dynamic>>(
      'https://api.open-meteo.com/v1/forecast',
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'current': 'temperature_2m,wind_speed_10m',
      },
    );

    return Weather.fromJson(response.data!);
  }
}
