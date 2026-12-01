class Anime {
  const Anime({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.episodeCount,
  });

  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String rating;
  final num? episodeCount;

  factory Anime.fromJson(Map<String, dynamic> data) {
    final attributes = data['attributes'];
    final safeAttributes = attributes is Map<String, dynamic>
        ? attributes
        : <String, dynamic>{};
    final poster = safeAttributes['posterImage'];
    final cover = safeAttributes['coverImage'];

    String? imageFrom(dynamic value) {
      if (value is! Map<String, dynamic>) return null;
      for (final size in ['medium', 'large', 'small']) {
        final image = value[size];
        if (image is String && image.isNotEmpty) return image;
      }
      return null;
    }

    final rawTitle = safeAttributes['canonicalTitle'];
    final rawDescription = safeAttributes['description'];
    final rawRating = safeAttributes['averageRating'];
    final rawEpisodeCount = safeAttributes['episodeCount'];
    final rawId = data['id'];
    final description = rawDescription is String
        ? rawDescription.trim()
        : '';

    return Anime(
      id: rawId is String ? rawId : '',
      title: rawTitle is String && rawTitle.trim().isNotEmpty
          ? rawTitle.trim()
          : 'Unknown title',
      description: description.isEmpty ? 'No description' : description,
      imageUrl: imageFrom(poster) ?? imageFrom(cover),
      rating: rawRating is String && rawRating.trim().isNotEmpty
          ? rawRating.trim()
          : 'N/A',
      episodeCount: rawEpisodeCount is num ? rawEpisodeCount : null,
    );
  }
}
