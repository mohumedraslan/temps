import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/api_exception.dart';

void main() {
  group('Anime.fromJson', () {
    test('uses the canonical title and reads rating and episode types', () {
      final anime = Anime.fromJson({
        'id': '123',
        'attributes': {
          'canonicalTitle': 'A real title',
          'description': 'A short description',
          'averageRating': '82.28',
          'episodeCount': 12,
          'posterImage': {
            'medium': 'https://example.com/poster.jpg',
          },
        },
      });

      expect(anime.id, '123');
      expect(anime.title, 'A real title');
      expect(anime.rating, isA<String>());
      expect(anime.episodeCount, isA<num>());
      expect(anime.imageUrl, 'https://example.com/poster.jpg');
    });

    test('uses fallbacks when optional attributes are missing or null', () {
      final anime = Anime.fromJson({
        'id': '456',
        'attributes': {
          'canonicalTitle': 'Upcoming show',
          'description': '  ',
          'averageRating': null,
          'episodeCount': null,
          'coverImage': null,
          'posterImage': null,
        },
      });

      expect(anime.description, 'No description');
      expect(anime.rating, 'N/A');
      expect(anime.episodeCount, isNull);
      expect(anime.imageUrl, isNull);
    });

    test('does not throw when attributes are missing', () {
      final anime = Anime.fromJson({'id': '789'});

      expect(anime.title, 'Unknown title');
      expect(anime.description, 'No description');
      expect(anime.rating, 'N/A');
      expect(anime.imageUrl, isNull);
    });
  });

  test('uses the API error detail as the user-facing message', () {
    final request = RequestOptions(path: '/anime');
    final exception = DioException(
      requestOptions: request,
      response: Response(
        requestOptions: request,
        statusCode: 400,
        data: {
          'errors': [
            {'detail': 'Limit exceeds maximum page size of 20.'},
          ],
        },
      ),
      type: DioExceptionType.badResponse,
    );

    expect(
      ApiException.fromDioException(exception).message,
      'Limit exceeds maximum page size of 20.',
    );
  });

  test('shows a clear message for a 406 response', () {
    final request = RequestOptions(path: '/anime');
    final exception = DioException(
      requestOptions: request,
      response: Response(requestOptions: request, statusCode: 406),
      type: DioExceptionType.badResponse,
    );

    expect(
      ApiException.fromDioException(exception).message,
      contains('406'),
    );
  });
}
