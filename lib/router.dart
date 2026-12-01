import 'package:go_router/go_router.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/auth_service.dart';
import 'package:myanime_1/fav_page.dart';
import 'package:myanime_1/favorites_service.dart';
import 'package:myanime_1/home_page.dart';
import 'package:myanime_1/login_page.dart';

GoRouter createRouter({
  required AuthService authService,
  required FavoritesService favoritesService,
  required AnimeService animeService,
}) {
  return GoRouter(
    initialLocation: authService.isLoggedIn ? '/home' : '/login',
    refreshListenable: authService,
    redirect: (context, state) {
      final isLoginPage = state.matchedLocation == '/login';
      if (!authService.isLoggedIn && !isLoginPage) return '/login';
      if (authService.isLoggedIn && isLoginPage) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginPage(authService: authService),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => HomePage(
          authService: authService,
          favoritesService: favoritesService,
          animeService: animeService,
        ),
      ),
      GoRoute(
        path: '/fav',
        builder: (context, state) => FavPage(
          authService: authService,
          favoritesService: favoritesService,
          animeService: animeService,
        ),
      ),
    ],
  );
}
