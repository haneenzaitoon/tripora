import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/destination.dart';

class DestinationApi {
  static const String _baseUrl =
      'https://en.wikipedia.org/w/rest.php/v1';

  static const String _summaryUrl =
      'https://en.wikipedia.org/api/rest_v1/page/summary';

  static const String _wikiApiUrl =
      'https://en.wikipedia.org/w/api.php';

  static const String _commonsApiUrl =
      'https://commons.wikimedia.org/w/api.php';

  final http.Client _client;

  DestinationApi({http.Client? client})
      : _client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'User-Agent': 'TravelApp/1.0 (Flutter)',
      };

  // --------------------------------------------------
  // CATEGORY DESTINATIONS
  // --------------------------------------------------

  static const Map<String, List<String>> _categories = {
    'popular': [
      'Eiffel Tower',
      'Pyramids of Giza',
      'Taj Mahal',
      'Machu Picchu',
      'Colosseum',
      'Santorini',
    ],

    'beaches': [
      'Whitehaven Beach',
      'Navagio Beach',
      'Bondi Beach',
      'Copacabana Beach',
      'Maya Bay',
      'Grace Bay',
      'Anse Source d’Argent',
      'Railay Beach',
      'Pink Sands Beach',
      'Matira Beach',
    ],

    'mountains': [
      'Mount Everest',
      'Matterhorn',
      'Mount Fuji',
      'Kilimanjaro',
      'Mont Blanc',
      'Dolomites',
    ],

    'cities': [
      'Paris',
      'Rome',
      'London',
      'Tokyo',
      'New York City',
      'Barcelona',
      'Dubai',
      'Istanbul',
    ],

    'historical places': [
      'Pyramids of Giza',
      'Petra',
      'Colosseum',
      'Machu Picchu',
      'Taj Mahal',
      'Angkor Wat',
    ],

    'islands': [
      'Bora Bora',
      'Maldives',
      'Santorini',
      'Bali',
      'Seychelles',
      'Palawan',
    ],

    'nature': [
      'Amazon rainforest',
      'Victoria Falls',
      'Grand Canyon',
      'Plitvice Lakes National Park',
      'Banff National Park',
      'Iguazu Falls',
    ],
  };

  static const Map<String, String> _categoryImageKeywords = {
    'popular': 'famous tourist destination landscape',
    'beaches': 'tropical beach sea ocean coastline white sand',
    'mountains': 'mountain peaks alpine landscape',
    'cities': 'city skyline streets architecture',
    'historical places': 'historical monument ancient architecture',
    'islands': 'tropical island aerial ocean',
    'nature': 'nature landscape waterfall forest',
  };

  // --------------------------------------------------
  // SEARCH DESTINATIONS
  // --------------------------------------------------

  Future<List<Destination>> searchDestinations(
    String query, {
    int limit = 20,
  }) async {
    if (query.trim().isEmpty) return [];

    final uri = Uri.parse('$_baseUrl/search/page').replace(
      queryParameters: {
        'q': query.trim(),
        'limit': limit.toString(),
      },
    );

    try {
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception(
          'Wikipedia search error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);
      final pages = data['pages'] as List? ?? [];

      final destinations = pages.map((item) {
        return Destination.fromSearchJson(
          item as Map<String, dynamic>,
        );
      }).toList();

      return await Future.wait(
        destinations.map(_getDestinationInformation),
      );
    } catch (e) {
      throw Exception('Could not load destinations: $e');
    }
  }

  // --------------------------------------------------
  // GET DESTINATION INFORMATION
  // --------------------------------------------------

  Future<Destination> _getDestinationInformation(
    Destination destination,
  ) async {
    String description = destination.description;
    String pageUrl = destination.pageUrl;
    String imageUrl = '';

    try {
      final uri = Uri.parse(
        '$_summaryUrl/${Uri.encodeComponent(destination.title)}',
      );

      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data =
            jsonDecode(response.body) as Map<String, dynamic>;

        description =
            data['extract']?.toString() ??
            data['description']?.toString() ??
            description;

        pageUrl =
            data['content_urls']?['desktop']?['page']?.toString() ??
            pageUrl;

        imageUrl =
            data['originalimage']?['source']?.toString() ??
            data['thumbnail']?['source']?.toString() ??
            '';
      }
    } catch (e) {
      debugPrint('Wikipedia summary error: $e');
    }

    if (!_isValidImageUrl(imageUrl)) {
      imageUrl = await _getFallbackImage(destination.title);
    }

    if (!_isValidImageUrl(imageUrl)) {
      imageUrl = await _getCommonsImage(destination.title);
    }

    return Destination(
      id: destination.id,
      title: destination.title,
      description: description,
      imageUrl: imageUrl,
      pageUrl: pageUrl,
    );
  }

  // --------------------------------------------------
  // GET DESTINATION DETAILS
  // --------------------------------------------------

  Future<Destination> getDestinationDetails(
    String title,
  ) async {
    final uri = Uri.parse(
      '$_summaryUrl/${Uri.encodeComponent(title)}',
    );

    try {
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 404) {
        throw Exception('Destination not found: $title');
      }

      if (response.statusCode != 200) {
        throw Exception(
          'Wikipedia error: ${response.statusCode}',
        );
      }

      final data =
          jsonDecode(response.body) as Map<String, dynamic>;

      String imageUrl =
          data['originalimage']?['source']?.toString() ??
          data['thumbnail']?['source']?.toString() ??
          '';

      if (!_isValidImageUrl(imageUrl)) {
        imageUrl = await _getFallbackImage(title);
      }

      if (!_isValidImageUrl(imageUrl)) {
        imageUrl = await _getCommonsImage(title);
      }

      return Destination(
        id: data['pageid'] ?? 0,
        title: data['title']?.toString() ?? title,
        description:
            data['extract']?.toString() ??
            data['description']?.toString() ??
            '',
        imageUrl: imageUrl,
        pageUrl:
            data['content_urls']?['desktop']?['page']?.toString() ??
            '',
      );
    } catch (e) {
      throw Exception(
        'Could not load destination details: $e',
      );
    }
  }

  // --------------------------------------------------
  // CATEGORY IMAGE SEARCH
  // --------------------------------------------------

  Future<Destination?> _getCategoryDestination(
    String title,
    String imageKeywords,
  ) async {
    try {
      // Get destination details from Wikipedia.
      final destination = await getDestinationDetails(title);

      // Search for a category-related image first.
      final categoryImage = await _getCommonsImage(
        '$title $imageKeywords',
      );

      if (_isValidImageUrl(categoryImage)) {
        return Destination(
          id: destination.id,
          title: destination.title,
          description: destination.description,
          imageUrl: categoryImage,
          pageUrl: destination.pageUrl,
        );
      }

      // Use Wikipedia image if Commons search fails.
      return destination;
    } catch (e) {
      debugPrint('Category destination error ($title): $e');
      return null;
    }
  }

  // --------------------------------------------------
  // GET DESTINATIONS BY CATEGORY
  // --------------------------------------------------

  Future<List<Destination>> getDestinationsByCategory(
    String category,
  ) async {
    final key = category.trim().toLowerCase();

    final titles = _categories[key];

    if (titles == null) {
      return getFeaturedDestinations();
    }

    final imageKeywords =
        _categoryImageKeywords[key] ?? 'travel destination';

    final results = await Future.wait(
      titles.map(
        (title) => _getCategoryDestination(
          title,
          imageKeywords,
        ),
      ),
    );

    return results.whereType<Destination>().toList();
  }

  // --------------------------------------------------
  // WIKIPEDIA PAGE IMAGES FALLBACK
  // --------------------------------------------------

  Future<String> _getFallbackImage(String title) async {
    try {
      final uri = Uri.parse(_wikiApiUrl).replace(
        queryParameters: {
          'action': 'query',
          'format': 'json',
          'prop': 'pageimages',
          'piprop': 'original|thumbnail',
          'pithumbsize': '1000',
          'titles': title,
        },
      );

      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final pages =
            data['query']?['pages'] as Map<String, dynamic>? ?? {};

        for (final page in pages.values) {
          final original =
              page['original']?['source']?.toString() ?? '';

          final thumbnail =
              page['thumbnail']?['source']?.toString() ?? '';

          if (_isValidImageUrl(original)) return original;

          if (_isValidImageUrl(thumbnail)) return thumbnail;
        }
      }
    } catch (e) {
      debugPrint('Wikipedia image fallback error: $e');
    }

    return '';
  }

  // --------------------------------------------------
  // WIKIMEDIA COMMONS IMAGE SEARCH
  // --------------------------------------------------

  Future<String> _getCommonsImage(String query) async {
    try {
      final uri = Uri.parse(_commonsApiUrl).replace(
        queryParameters: {
          'action': 'query',
          'format': 'json',
          'generator': 'search',
          'gsrsearch': query,
          'gsrnamespace': '6',
          'gsrlimit': '5',
          'prop': 'imageinfo',
          'iiprop': 'url',
          'iiurlwidth': '1000',
        },
      );

      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final pages =
            data['query']?['pages'] as Map<String, dynamic>? ?? {};

        for (final page in pages.values) {
          final imageInfo = page['imageinfo'] as List?;

          if (imageInfo == null || imageInfo.isEmpty) continue;

          final image = imageInfo.first as Map<String, dynamic>;

          final thumbnail =
              image['thumburl']?.toString() ?? '';

          final original =
              image['url']?.toString() ?? '';

          if (_isValidImageUrl(thumbnail)) return thumbnail;

          if (_isValidImageUrl(original)) return original;
        }
      }
    } catch (e) {
      debugPrint('Commons image error: $e');
    }

    return '';
  }

  // --------------------------------------------------
  // VALIDATE IMAGE URL
  // --------------------------------------------------

  bool _isValidImageUrl(String url) {
    if (url.trim().isEmpty) return false;

    final uri = Uri.tryParse(url);

    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  // --------------------------------------------------
  // FEATURED DESTINATIONS
  // --------------------------------------------------

  Future<List<Destination>> getFeaturedDestinations() {
    return getDestinationsByCategory('popular');
  }

  // --------------------------------------------------
  // DISPOSE
  // --------------------------------------------------

  void dispose() {
    _client.close();
  }
}