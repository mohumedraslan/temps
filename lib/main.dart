import 'package:flutter/material.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/auth_service.dart';
import 'package:myanime_1/favorites_service.dart';
import 'package:myanime_1/router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final authService = AuthService(preferences);
  await authService.restoreSession();

  runApp(
    MyApp(
      authService: authService,
      favoritesService: FavoritesService(preferences),
      animeService: AnimeService(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    required this.authService,
    required this.favoritesService,
    required this.animeService,
  });

  final AuthService authService;
  final FavoritesService favoritesService;
  final AnimeService animeService;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final _router = createRouter(
    authService: widget.authService,
    favoritesService: widget.favoritesService,
    animeService: widget.animeService,
  );

  @override
  void dispose() {
    _router.dispose();
    widget.authService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MyAnime',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7662B5),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: false),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
        ),
      ),
      routerConfig: _router,
    );
  }
}
