import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/app_drawer.dart';
import 'package:myanime_1/auth_service.dart';
import 'package:myanime_1/favorites_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.authService,
    required this.favoritesService,
    required this.animeService,
  });

  final AuthService authService;
  final FavoritesService favoritesService;
  final AnimeService animeService;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final List<Anime> _anime = [];
  final Set<String> _favoriteIds = {};

  Timer? _searchTimer;
  Uri? _nextPage;
  String _query = '';
  String? _status;
  String? _error;
  int? _totalCount;
  int _requestVersion = 0;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    debugPrint('Home: initState');
    _scrollController.addListener(_onScroll);
    _reloadFavoriteIds();
    _loadFirstPage();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _reloadFavoriteIds() {
    final username = widget.authService.username;
    if (username == null) return;
    _favoriteIds
      ..clear()
      ..addAll(widget.favoritesService.getIds(username));
    if (mounted) setState(() {});
  }

  Future<void> _openFavorites() async {
    await context.push<void>('/fav');
    if (!mounted) return;
    _reloadFavoriteIds();
  }

  void _onSearchChanged(String value) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _query = value.trim();
      _loadFirstPage();
    });
  }

  Future<void> _loadFirstPage() async {
    final requestVersion = ++_requestVersion;
    setState(() {
      _anime.clear();
      _nextPage = null;
      _hasMore = true;
      _totalCount = null;
      _error = null;
      _isLoading = true;
      _isLoadingMore = false;
    });

    try {
      final page = await widget.animeService.getPage(
        search: _query,
        status: _status,
      );
      if (!mounted || requestVersion != _requestVersion) return;
      setState(() {
        _anime.addAll(page.anime);
        _nextPage = page.nextPage;
        _hasMore = page.nextPage != null;
        _totalCount = page.totalCount;
      });
    } on ApiException catch (exception) {
      if (!mounted || requestVersion != _requestVersion) return;
      setState(() => _error = exception.message);
    } finally {
      if (mounted && requestVersion == _requestVersion) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadMore() async {
    final nextPage = _nextPage;
    if (_isLoading || _isLoadingMore || !_hasMore || nextPage == null) return;

    final requestVersion = _requestVersion;
    setState(() {
      _isLoadingMore = true;
      _error = null;
    });
    try {
      final page = await widget.animeService.getPage(nextPage: nextPage);
      if (!mounted || requestVersion != _requestVersion) return;
      setState(() {
        _anime.addAll(page.anime);
        _nextPage = page.nextPage;
        _hasMore = page.nextPage != null;
      });
    } on ApiException catch (exception) {
      if (!mounted || requestVersion != _requestVersion) return;
      setState(() => _error = exception.message);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(exception.message),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: _loadMore,
          ),
        ),
      );
    } finally {
      if (mounted && requestVersion == _requestVersion) {
        setState(() => _isLoadingMore = false);
      }
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  Widget _emptyScrollable(Widget child) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.65,
          child: Center(child: child),
        ),
      ],
    );
  }

  Future<void> _toggleFavorite(Anime anime) async {
    final username = widget.authService.username;
    if (username == null || anime.id.isEmpty) return;

    try {
      if (_favoriteIds.contains(anime.id)) {
        await widget.favoritesService.remove(username, anime.id);
      } else {
        await widget.favoritesService.add(username, anime.id);
      }
      if (!mounted) return;
      setState(() {
        if (_favoriteIds.contains(anime.id)) {
          _favoriteIds.remove(anime.id);
        } else {
          _favoriteIds.add(anime.id);
        }
      });
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save favourite: $error')),
      );
    }
  }

  Widget _buildGrid() {
    if (_isLoading && _anime.isEmpty) {
      return _emptyScrollable(const CircularProgressIndicator());
    }

    if (_anime.isEmpty && _error != null) {
      return _emptyScrollable(
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_outlined, size: 44),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _loadFirstPage,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_anime.isEmpty && _totalCount == 0) {
      return _emptyScrollable(
        Text(
          'No results for "$_query"',
          textAlign: TextAlign.center,
        ),
      );
    }

    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 900 ? 4 : width >= 600 ? 3 : 2;
    final extraItem = _isLoadingMore || (_hasMore && _error != null) ? 1 : 0;

    return GridView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        childAspectRatio: 0.62,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _anime.length + extraItem,
      itemBuilder: (context, index) {
        if (index >= _anime.length) {
          return Center(
            child: _isLoadingMore
                ? const CircularProgressIndicator()
                : const Text('Scroll to try loading again'),
          );
        }
        final anime = _anime[index];
        return AnimeCard(
          anime: anime,
          isFavorite: _favoriteIds.contains(anime.id),
          onFavoriteTap: () => _toggleFavorite(anime),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyAnime'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: DropdownButton<String?>(
              value: _status,
              underline: const SizedBox.shrink(),
              icon: const Icon(Icons.filter_list),
              items: const [
                DropdownMenuItem(value: null, child: Text('All anime')),
                DropdownMenuItem(
                  value: 'upcoming',
                  child: Text('Upcoming'),
                ),
              ],
              onChanged: (value) {
                if (_status == value) return;
                setState(() => _status = value);
                _loadFirstPage();
              },
            ),
          ),
        ],
      ),
      drawer: AppDrawer(
        authService: widget.authService,
        currentPage: '/home',
        onFavoritesTap: _openFavorites,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search anime',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                        icon: const Icon(Icons.clear),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadFirstPage,
              child: _buildGrid(),
            ),
          ),
        ],
      ),
    );
  }
}
