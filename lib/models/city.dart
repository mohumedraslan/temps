class City {
  const City({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final double latitude;
  final double longitude;

  static const cairo = City(
    name: 'Cairo',
    latitude: 30.04,
    longitude: 31.24,
  );
  static const amman = City(
    name: 'Amman',
    latitude: 31.95,
    longitude: 35.93,
  );
  static const riyadh = City(
    name: 'Riyadh',
    latitude: 24.71,
    longitude: 46.68,
  );
  static const dubai = City(
    name: 'Dubai',
    latitude: 25.20,
    longitude: 55.27,
  );
  static const london = City(
    name: 'London',
    latitude: 51.51,
    longitude: -0.13,
  );

  static const cities = [cairo, amman, riyadh, dubai, london];
}
