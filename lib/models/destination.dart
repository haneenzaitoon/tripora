class Destination {
  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final String pageUrl;

  const Destination({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.pageUrl,
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    final thumbnail = json['thumbnail'];

    return Destination(
      id: json['pageid'] ?? json['id'] ?? 0,
      title: json['title']?.toString() ?? 'Unknown destination',
      description:
          json['extract']?.toString() ??
          json['description']?.toString() ??
          '',
      imageUrl: thumbnail is Map
          ? (thumbnail['source']?.toString() ??
              thumbnail['url']?.toString() ??
              '')
          : '',
      pageUrl:
          json['content_urls']?['desktop']?['page']?.toString() ?? '',
    );
  }

  factory Destination.fromSearchJson(
    Map<String, dynamic> json,
  ) {
    final thumbnail = json['thumbnail'];

    return Destination(
      id: json['id'] ?? 0,
      title: json['title']?.toString() ?? 'Unknown destination',
      description:
          json['extract']?.toString() ??
          json['description']?.toString() ??
          '',
      imageUrl: thumbnail is Map
          ? (thumbnail['url']?.toString() ??
              thumbnail['source']?.toString() ??
              '')
          : '',
      pageUrl:
          json['content_urls']?['desktop']?['page']?.toString() ?? '',
    );
  }
}