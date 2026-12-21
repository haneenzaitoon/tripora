import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../services/favorite_service.dart';
import '../theme.dart';

class FavoriteButton extends StatefulWidget {
  final Destination destination;
  final bool showBackground;

  const FavoriteButton({
    super.key,
    required this.destination,
    this.showBackground = false,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  final FavoriteService _service = FavoriteService();
  late Stream<bool> _favoriteStream;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _favoriteStream = _service.watchIsFavorite(widget.destination);
  }

  @override
  void didUpdateWidget(covariant FavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.destination.id != widget.destination.id ||
        oldWidget.destination.title != widget.destination.title) {
      _favoriteStream = _service.watchIsFavorite(widget.destination);
    }
  }

  Future<void> _toggle(bool isFavorite) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _service.toggleFavorite(
        widget.destination,
        currentlyFavorite: isFavorite,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isFavorite
              ? 'Removed from Favorites'
              : 'Added to Favorites'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update Favorites: $error')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _favoriteStream,
      builder: (context, snapshot) {
        final isFavorite = snapshot.data ?? false;
        return IconButton(
          tooltip: isFavorite ? 'Remove from Favorites' : 'Add to Favorites',
          onPressed: _busy || snapshot.hasError
              ? null
              : () => _toggle(isFavorite),
          icon: _busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? AppTheme.danger : AppTheme.ink,
                ),
          style: widget.showBackground
              ? IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppTheme.ink, width: 2),
                )
              : null,
        );
      },
    );
  }
}
