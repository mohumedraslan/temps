class Weather {
  const Weather({
    required this.temperature,
    required this.windSpeed,
  });

  final double temperature;
  final double windSpeed;

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return Weather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
    );
  }
}
