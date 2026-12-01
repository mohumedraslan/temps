import 'package:flutter/foundation.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/api_client.dart';
import 'package:myanime_1/api_exception.dart';

class AnimePage {
  const AnimePage({
    required this.anime,
    required this.nextPage,
    required this.totalCount,
  });

  final List<Anime> anime;
  final Uri? nextPage;
  final int? totalCount;
}

class AnimeService {
  static const _fields =
      'canonicalTitle,description,averageRating,episodeCount,posterImage,coverImage';

  Future<AnimePage> getPage({
    String? search,
    String? status,
    List<String>? ids,
    Uri? nextPage,
  }) async {
    try {
      final response = nextPage == null
          ? await ApiClient.dio.get(
              '/anime',
              queryParameters: {
                'fields[anime]': _fields,
                'page[limit]': 20,
                'page[offset]': 0,
                if (search != null && search.isNotEmpty) 'filter[text]': search,
                if (status != null && status.isNotEmpty)
                  'filter[status]': status,
                if (ids != null && ids.isNotEmpty) 'filter[id]': ids.join(','),
              },
            )
          : await ApiClient.dio.getUri(nextPage);

      final body = response.data;
      if (body is! Map<String, dynamic>) {
        throw const ApiException('The server returned an invalid response.');
      }

      final rawItems = body['data'];
      if (rawItems is! List) {
        throw const ApiException('The server returned an invalid anime list.');
      }

      final anime = <Anime>[];
      for (final item in rawItems) {
        if (item is! Map<String, dynamic>) {
          debugPrint('Skipping an anime with an invalid JSON shape.');
          continue;
        }
        try {
          final parsed = Anime.fromJson(item);
          if (parsed.id.isEmpty) {
            debugPrint('Skipping an anime without an id.');
            continue;
          }
          anime.add(parsed);
        } on Object catch (error) {
          debugPrint('Skipping an anime that could not be read: $error');
        }
      }

      final links = body['links'];
      final next = links is Map<String, dynamic> ? links['next'] : null;
      final meta = body['meta'];
      final count = meta is Map<String, dynamic> ? meta['count'] : null;
      final parsedNext = next is String && next.isNotEmpty
          ? Uri.tryParse(next)
          : null;

      return AnimePage(
        anime: anime,
        nextPage: parsedNext,
        totalCount: count is int ? count : null,
      );
    } on DioException catch (exception) {
      throw ApiException.fromDioException(exception);
    }
  }
}
