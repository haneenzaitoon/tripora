import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/favorite_destination.dart';
import '../providers/navigation_provider.dart';
import '../services/favorite_service.dart';
import '../theme.dart';
import '../widgets/widget.dart';
import 'destination_details.dart';
import 'trip_media_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoriteService _service = FavoriteService();
  late Stream<List<FavoriteDestination>> _favoritesStream;

  @override
  void initState() {
    super.initState();
    _favoritesStream = _service.watchFavorites();
  }

  void _retry() {
    setState(() => _favoritesStream = _service.watchFavorites());
  }

  @override
  Widget build(BuildContext context) {
    // الخلفية والـ AppBar جايين من AppTheme.light() في theme.dart
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        actions: [
          IconButton(
            tooltip: 'Trip Photo Gallery',
            icon: const Icon(Icons.photo_library_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TripMediaScreen()),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<FavoriteDestination>>(
        stream: _favoritesStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _MessageState(
              icon: Icons.cloud_off_outlined,
              title: 'Could not load Favorites',
              message: 'Check your internet connection and try again.',
              actionLabel: 'Retry',
              onAction: _retry,
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final favorites = snapshot.data ?? [];
          if (favorites.isEmpty) {
            return _MessageState(
              icon: Icons.favorite_border,
              title: 'No favorites yet',
              message: 'Save places you love and they will appear here.',
              actionLabel: 'Explore destinations',
              onAction: () => context.read<NavigationProvider>().goTo(NavTab.explore),
            );
          }

          return RefreshIndicator(
            color: AppTheme.violet,
            backgroundColor: Colors.white,
            onRefresh: () async => _retry(),
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: favorites.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _FavoriteCard(
                favorite: favorites[index],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DestinationDetails(
                      destination: favorites[index].destination,
                    ),
                  ),
                ),
                onRemove: () async {
                  try {
                    await _service.removeFavorite(favorites[index].destination);
                  } catch (error) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Could not remove favorite: $error')),
                    );
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final FavoriteDestination favorite;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _FavoriteCard({
    required this.favorite,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final destination = favorite.destination;

    // كارت بستايل الاستيكر: حدود ink + ظل صلب
    return Container(
      margin: const EdgeInsets.only(right: 4, bottom: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.ink, width: 2),
        boxShadow: AppTheme.hardShadow(),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.white,
          child: InkWell(
            onTap: onTap,
            child: Row(
              children: [
                // الصورة + خط ink على يمينها
                DecoratedBox(
                  decoration: const BoxDecoration(
                    border: Border(
                      right: BorderSide(color: AppTheme.ink, width: 2),
                    ),
                  ),
                  child: SizedBox(
                    width: 112,
                    height: 112,
                    child: destination.imageUrl.isEmpty
                        ? Container(
                            color: AppTheme.mint.withValues(alpha: 0.5),
                            child: const Icon(
                              Icons.landscape,
                              size: 38,
                              color: AppTheme.ink,
                            ),
                          )
                        : Image.network(
                            destination.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: AppTheme.mint.withValues(alpha: 0.5),
                              child: const Icon(
                                Icons.broken_image_outlined,
                                color: AppTheme.ink,
                              ),
                            ),
                          ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          destination.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          destination.description.isEmpty
                              ? 'Explore this destination'
                              : destination.description,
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
                ),
                IconButton(
                  tooltip: 'Remove from Favorites',
                  onPressed: onRemove,
                  icon: const Icon(Icons.favorite, color: AppTheme.danger),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HeaderIcon(icon),
            const SizedBox(height: 22),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.ink,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.ink.withValues(alpha: 0.7),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: 240,
              child: PrimaryButton(text: actionLabel, onPressed: onAction),
            ),
          ],
        ),
      ),
    );
  }
}
