# Weather app

This is my small Riverpod weather app. It gets the current temperature and wind
speed from Open-Meteo, and you can pick a city from the list.

Run it with:

```sh
flutter pub get
flutter run
```

The city selection is in a `NotifierProvider`. The weather `FutureProvider`
watches the selected city, so changing the dropdown loads the new city's
weather. The refresh button invalidates that provider.

## Screenshots

### Loading

![Weather loading screen](test/screenshots/weather-loading.png)

### Data

![Weather data screen](test/screenshots/weather-data.png)

## API

Open-Meteo doesn't need an API key. The app asks for current temperature and
wind speed in Cairo, Amman, Riyadh, Dubai, or London.
