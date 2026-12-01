import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/app_drawer.dart';
import 'package:myanime_1/auth_service.dart';
import 'package:myanime_1/favorites_service.dart';

class FavPage extends StatefulWidget {
  const FavPage({
    super.key,
    required this.authService,
    required this.favoritesService,
    required this.animeService,
  });

  final AuthService authService;
  final FavoritesService favoritesService;
  final AnimeService animeService;

  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  List<Anime> _anime = [];
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final username = widget.authService.username;
    if (username == null) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final ids = widget.favoritesService.getIds(username);
      final anime = ids.isEmpty
          ? <Anime>[]
          : (await widget.animeService.getPage(ids: ids)).anime;
      if (!mounted) return;
      setState(() => _anime = anime);
    } on ApiException catch (exception) {
      if (!mounted) return;
      setState(() => _error = exception.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _removeFavorite(Anime anime) async {
    final username = widget.authService.username;
    if (username == null) return;
    try {
      await widget.favoritesService.remove(username, anime.id);
      if (!mounted) return;
      setState(() {
        _anime = _anime.where((item) => item.id != anime.id).toList();
      });
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not remove favourite: $error')),
      );
    }
  }

  Widget _body() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_outlined, size: 44),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _loadFavorites,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    if (_anime.isEmpty) {
      return const Center(child: Text('No favourites yet'));
    }

    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 900 ? 4 : width >= 600 ? 3 : 2;
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        childAspectRatio: 0.62,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _anime.length,
      itemBuilder: (context, index) {
        final anime = _anime[index];
        return AnimeCard(
          anime: anime,
          isFavorite: true,
          onFavoriteTap: () => _removeFavorite(anime),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      drawer: AppDrawer(
        authService: widget.authService,
        currentPage: '/fav',
      ),
      body: RefreshIndicator(
        onRefresh: _loadFavorites,
        child: _isLoading || _error != null || _anime.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.7,
                    child: _body(),
                  ),
                ],
              )
            : _body(),
      ),
    );
  }
}
