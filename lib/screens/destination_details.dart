import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';

import '../models/destination.dart';
import '../widgets/favorite_button.dart';

class DestinationDetails extends StatelessWidget {
  final Destination destination;

  const DestinationDetails({
    super.key,
    required this.destination,
  });

  Future<void> _openWebsite() async {
    final url = Uri.tryParse(destination.pageUrl);

    if (url == null ||
        !url.hasScheme ||
        !url.host.isNotEmpty) {
      return;
    }

    await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _shareDestination(BuildContext context) async {
    final text =
        '${destination.title}\n\n'
        '${destination.description}\n\n'
        '${destination.pageUrl}';

    await Clipboard.setData(ClipboardData(text: text));

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Destination information copied!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: Text(
          destination.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          FavoriteButton(destination: destination),
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Share destination',
            onPressed: () => _shareDestination(context),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // DESTINATION IMAGE
            SizedBox(
              width: double.infinity,
              height: 280,
              child: destination.imageUrl.trim().isNotEmpty
                  ? Image.network(
                      destination.imageUrl,
                      fit: BoxFit.cover,

                      loadingBuilder:
                          (context, child, progress) {
                        if (progress == null) return child;

                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      },

                      errorBuilder:
                          (context, error, stackTrace) {
                        return _imagePlaceholder();
                      },
                    )
                  : _imagePlaceholder(),
            ),

            // DESTINATION INFORMATION
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    destination.title,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.blue,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Explore ${destination.title}',
                          style: const TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'About this destination',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    destination.description.isNotEmpty
                        ? destination.description
                        : 'No description available.',
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.7,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // READ MORE BUTTON
                  if (destination.pageUrl.isNotEmpty)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _openWebsite,
                        icon: const Icon(Icons.open_in_browser),
                        label: const Text('Read More'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 15),

                  // SHARE BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _shareDestination(context),
                      icon: const Icon(Icons.share),
                      label: const Text('Share Destination'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: Colors.blueGrey.shade100,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 65,
          color: Colors.blueGrey.shade400,
        ),
      ),
    );
  }
}