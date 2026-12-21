import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/destination.dart';
import '../theme.dart';

class DestinationCard extends StatefulWidget {
  final Destination destination;
  final VoidCallback onTap;

  const DestinationCard({
    super.key,
    required this.destination,
    required this.onTap,
  });

  @override
  State<DestinationCard> createState() => _DestinationCardState();
}

class _DestinationCardState extends State<DestinationCard> {
  String? _currentImageUrl;
  bool _isLoading = true;
  bool _triedFallback = false;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(covariant DestinationCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.destination.id != widget.destination.id ||
        oldWidget.destination.imageUrl != widget.destination.imageUrl) {
      _currentImageUrl = null;
      _triedFallback = false;
      _isLoading = true;
      _loadImage();
    }
  }

  Future<void> _loadImage() async {
    final imageUrl = widget.destination.imageUrl.trim();

    if (imageUrl.isEmpty) {
      await _loadFallbackImage();
      return;
    }

    if (!mounted) return;

    setState(() {
      _currentImageUrl = imageUrl;
      _isLoading = true;
    });
  }

  Future<void> _loadFallbackImage() async {
    if (_triedFallback) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _currentImageUrl = null;
        });
      }
      return;
    }

    _triedFallback = true;

    try {
      final uri = Uri.https(
        'commons.wikimedia.org',
        '/w/api.php',
        {
          'action': 'query',
          'format': 'json',
          'generator': 'search',
          'gsrsearch': '${widget.destination.title} landmark',
          'gsrnamespace': '6',
          'gsrlimit': '5',
          'prop': 'imageinfo',
          'iiprop': 'url',
          'iiurlwidth': '1000',
          'origin': '*',
        },
      );

      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'User-Agent': 'TravelApp/1.0 (Flutter)',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final pages =
            data['query']?['pages'] as Map<String, dynamic>? ?? {};

        for (final page in pages.values) {
          final imageInfo = page['imageinfo'] as List?;

          if (imageInfo == null || imageInfo.isEmpty) continue;

          final image = imageInfo.first as Map<String, dynamic>;

          final url =
              image['thumburl']?.toString() ??
              image['url']?.toString() ??
              '';

          final parsedUrl = Uri.tryParse(url);

          if (parsedUrl != null &&
              parsedUrl.hasScheme &&
              parsedUrl.host.isNotEmpty) {
            if (!mounted) return;

            setState(() {
              _currentImageUrl = url;
              _isLoading = true;
            });

            return;
          }
        }
      }
    } catch (e) {
      debugPrint('Fallback image error: $e');
    }

    if (mounted) {
      setState(() {
        _currentImageUrl = null;
        _isLoading = false;
      });
    }
  }

  void _onImageError() {
    if (!_triedFallback) {
      _loadFallbackImage();
    } else if (mounted) {
      setState(() {
        _currentImageUrl = null;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // كارت بستايل "الاستيكر": حدود ink + ظل صلب (نفس TripPanel)
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 4, bottom: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.ink, width: 2),
          boxShadow: AppTheme.hardShadow(),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: _buildImage(),
                ),
              ),
              // خط فاصل بين الصورة والنص
              const Divider(height: 2, thickness: 2, color: AppTheme.ink),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.destination.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.destination.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppTheme.ink.withValues(alpha: 0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (_isLoading && _currentImageUrl == null) {
      return _loading();
    }

    if (_currentImageUrl == null || _currentImageUrl!.isEmpty) {
      return _placeholder();
    }

    return Image.network(
      _currentImageUrl!,
      key: ValueKey(_currentImageUrl),
      width: double.infinity,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          if (_isLoading && mounted) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _isLoading = false;
                });
              }
            });
          }
          return child;
        }

        return _loading();
      },
      errorBuilder: (context, error, stackTrace) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _onImageError();
          }
        });

        return _loading();
      },
    );
  }

  Widget _loading() {
    return Container(
      color: AppTheme.bg,
      child: const Center(
        child: CircularProgressIndicator(color: AppTheme.violet),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: double.infinity,
      color: AppTheme.mint.withValues(alpha: 0.5),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.landscape_rounded,
            size: 55,
            color: AppTheme.ink,
          ),
          SizedBox(height: 8),
          Text(
            'No image available',
            style: TextStyle(
              color: AppTheme.ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
