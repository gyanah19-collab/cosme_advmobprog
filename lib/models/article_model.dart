enum ArticleKind {
  article,
  analysis,
  report,
  petition,
}

class Article {
  const Article({
    required this.id,
    required this.title,
    required this.summary,
    required this.source,
    required this.url,
    required this.category,
    required this.kind,
    required this.imagePath,
    this.author,
    this.publishedDate,
  });

  final int id;
  final String title;
  final String summary;
  final String source;
  final String url;
  final String category;
  final ArticleKind kind;

  // Local image for each article
  final String imagePath;

  final String? author;
  final String? publishedDate;

  String get kindLabel {
    switch (kind) {
      case ArticleKind.article:
        return 'Article';

      case ArticleKind.analysis:
        return 'Analysis';

      case ArticleKind.report:
        return 'Report';

      case ArticleKind.petition:
        return 'Petition';
    }
  }
}

class SourceMetadata {
  const SourceMetadata({
    this.title,
    this.description,
    this.author,
    this.publisher,
    this.imageUrl,
    this.logoUrl,
    this.date,
  });

  final String? title;
  final String? description;
  final String? author;
  final String? publisher;
  final String? imageUrl;
  final String? logoUrl;
  final String? date;

  factory SourceMetadata.fromMicrolink(
    Map<String, dynamic> json,
  ) {
    final data = json['data'];

    if (data is! Map<String, dynamic>) {
      return const SourceMetadata();
    }

    String? getNestedUrl(dynamic value) {
      if (value is Map<String, dynamic>) {
        return value['url']?.toString();
      }

      return null;
    }

    return SourceMetadata(
      title: data['title']?.toString(),
      description: data['description']?.toString(),
      author: data['author']?.toString(),
      publisher: data['publisher']?.toString(),
      imageUrl: getNestedUrl(data['image']),
      logoUrl: getNestedUrl(data['logo']),
      date: data['date']?.toString(),
    );
  }
}