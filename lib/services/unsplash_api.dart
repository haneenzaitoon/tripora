import 'dart:convert';
import 'package:http/http.dart' as http;

class UnsplashPhoto {
  final String imageUrl;
  final String photographer;
  final String photographerUrl;
  final String photoUrl;

  const UnsplashPhoto({
    required this.imageUrl,
    required this.photographer,
    required this.photographerUrl,
    required this.photoUrl,
  });
}

class UnsplashApi {
  static const String _accessKey =
      String.fromEnvironment('UNSPLASH_ACCESS_KEY');

  static const String _baseUrl =
      'https://api.unsplash.com';

  final http.Client _client;

  UnsplashApi({http.Client? client})
      : _client = client ?? http.Client();

  bool get isConfigured => _accessKey.isNotEmpty;

  Future<UnsplashPhoto?> searchPhoto(
    String destination, {
    String orientation = 'landscape',
  }) async {
    if (!isConfigured || destination.trim().isEmpty) {
      return null;
    }

    final uri = Uri.parse('$_baseUrl/search/photos').replace(
      queryParameters: {
        'query': '$destination travel landmark',
        'per_page': '1',
        'orientation': orientation,
        'content_filter': 'high',
      },
    );

    try {
      final response = await _client.get(
        uri,
        headers: {
          'Authorization': 'Client-ID $_accessKey',
          'Accept-Version': 'v1',
        },
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception(
          'Unsplash error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);
      final results = data['results'] as List? ?? [];

      if (results.isEmpty) return null;

      final photo = results.first as Map<String, dynamic>;
      final urls = photo['urls'] as Map<String, dynamic>? ?? {};
      final user = photo['user'] as Map<String, dynamic>? ?? {};
      final userLinks =
          user['links'] as Map<String, dynamic>? ?? {};
      final links = photo['links'] as Map<String, dynamic>? ?? {};

      final imageUrl = urls['regular']?.toString() ?? '';

      if (imageUrl.isEmpty) return null;

      return UnsplashPhoto(
        imageUrl: imageUrl,
        photographer: user['name']?.toString() ?? 'Photographer',
        photographerUrl: _addUtm(
          userLinks['html']?.toString() ?? '',
        ),
        photoUrl: _addUtm(
          links['html']?.toString() ?? '',
        ),
      );
    } catch (e) {
      // Wikipedia will be used as a fallback.
      return null;
    }
  }

  String _addUtm(String url) {
    if (url.isEmpty) return '';

    final uri = Uri.tryParse(url);
    if (uri == null) return url;

    return uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        'utm_source': 'travel_app',
        'utm_medium': 'referral',
      },
    ).toString();
  }

  void dispose() {
    _client.close();
  }
}