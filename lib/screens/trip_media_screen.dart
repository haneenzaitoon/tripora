import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/trip_photo.dart';
import '../services/trip_media_service.dart';

class TripMediaScreen extends StatefulWidget {
  const TripMediaScreen({super.key});

  @override
  State<TripMediaScreen> createState() => _TripMediaScreenState();
}

class _TripMediaScreenState extends State<TripMediaScreen> {
  final TripMediaService _service = TripMediaService();
  final ImagePicker _picker = ImagePicker();
  late Stream<List<TripPhoto>> _photosStream;
  bool _uploading = false;
  String? _uploadError;

  @override
  void initState() {
    super.initState();
    _photosStream = _service.watchPhotos();
  }

  Future<void> _pickAndUpload() async {
    if (_uploading) return;
    setState(() {
      _uploading = true;
      _uploadError = null;
    });

    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 82,
        maxWidth: 1800,
      );
      if (image == null) return;

      final bytes = await image.readAsBytes();
      final extension = image.name.split('.').last.toLowerCase();
      final contentType = switch (extension) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        'gif' => 'image/gif',
        'heic' || 'heif' => 'image/heic',
        _ => 'image/jpeg',
      };
      await _service.uploadPhoto(
        bytes: bytes,
        fileName: image.name,
        contentType: contentType,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo uploaded successfully.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _uploadError = error.toString());
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _delete(TripPhoto photo) async {
    try {
      await _service.deletePhoto(photo);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo deleted.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete photo: $error')),
      );
    }
  }

  void _retry() {
    setState(() => _photosStream = _service.watchPhotos());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Trip Photo Gallery'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _uploading ? null : _pickAndUpload,
        icon: _uploading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.add_photo_alternate_outlined),
        label: Text(_uploading ? 'Uploading...' : 'Add photo'),
      ),
      body: Column(
        children: [
          if (_uploadError != null)
            MaterialBanner(
              content: Text(_uploadError!),
              leading: const Icon(Icons.error_outline, color: Colors.red),
              actions: [
                TextButton(
                  onPressed: () => setState(() => _uploadError = null),
                  child: const Text('Dismiss'),
                ),
              ],
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Your travel memories',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<TripPhoto>>(
              stream: _photosStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _GalleryState(
                    icon: Icons.cloud_off_outlined,
                    message: 'Could not load photos. Check your connection.',
                    action: 'Retry',
                    onPressed: _retry,
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final photos = snapshot.data ?? [];
                if (photos.isEmpty) {
                  return _GalleryState(
                    icon: Icons.photo_library_outlined,
                    message: 'No photos yet. Add your first travel memory.',
                    action: 'Upload a photo',
                    onPressed: _pickAndUpload,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => _retry(),
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 90),
                    itemCount: photos.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.86,
                    ),
                    itemBuilder: (context, index) => _PhotoCard(
                      photo: photos[index],
                      onDelete: () => _delete(photos[index]),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  final TripPhoto photo;
  final VoidCallback onDelete;

  const _PhotoCard({required this.photo, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            photo.downloadUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : const Center(child: CircularProgressIndicator()),
            errorBuilder: (_, __, ___) => Container(
              color: Colors.blueGrey.shade100,
              child: const Icon(Icons.broken_image_outlined, size: 42),
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: IconButton.filledTonal(
              tooltip: 'Delete photo',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.92)),
            ),
          ),
          if (photo.caption.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                color: Colors.black54,
                child: Text(
                  photo.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GalleryState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String action;
  final VoidCallback onPressed;

  const _GalleryState({
    required this.icon,
    required this.message,
    required this.action,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.blueGrey),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            FilledButton(onPressed: onPressed, child: Text(action)),
          ],
        ),
      ),
    );
  }
}
