import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myanime_1/auth_service.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.authService,
    required this.currentPage,
    this.onFavoritesTap,
  });

  final AuthService authService;
  final String currentPage;
  final Future<void> Function()? onFavoritesTap;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(authService.username ?? 'User'),
              accountEmail: const Text('MyAnime account'),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.person_outline),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Home'),
              selected: currentPage == '/home',
              onTap: () {
                if (currentPage == '/home') {
                  Navigator.pop(context);
                } else {
                  context.go('/home');
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite_border),
              title: const Text('Favourites'),
              selected: currentPage == '/fav',
              onTap: () async {
                if (currentPage == '/fav') {
                  Navigator.pop(context);
                  return;
                }
                if (onFavoritesTap != null) {
                  Navigator.pop(context);
                  await onFavoritesTap!();
                } else {
                  context.go('/fav');
                }
              },
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              onTap: () async {
                Navigator.pop(context);
                await authService.logOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}
