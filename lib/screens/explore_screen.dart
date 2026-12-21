import 'dart:async';

import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../services/destination_api.dart';
import '../widgets/destination_card.dart';
import '../widgets/loading_error_widget.dart';
import 'destination_details.dart';

import '../theme.dart';
import '../utils/responsive.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final DestinationApi _api = DestinationApi();

  final TextEditingController _searchController =
      TextEditingController();

  final List<String> _categories = [
    'Popular',
    'Beaches',
    'Mountains',
    'Cities',
    'Historical Places',
    'Islands',
    'Nature',
  ];

  String _selectedCategory = 'Popular';
  String _searchQuery = '';
  Timer? _debounce;

  Future<List<Destination>>? _destinationsFuture;


  // ignore: unused_field
  int _requestNumber = 0;

  @override
  void initState() {
    super.initState();
    _loadCategory('Popular');
  }

  // --------------------------------------------------
  // LOAD CATEGORY
  // --------------------------------------------------

  void _loadCategory(String category) {
    _debounce?.cancel();
    _searchController.clear();

    setState(() {
      _selectedCategory = category;
      _searchQuery = '';

      _requestNumber++;

      if (category == 'Popular') {
        _destinationsFuture =
            _api.getFeaturedDestinations();
      } else {
        _destinationsFuture =
            _api.getDestinationsByCategory(category);
      }
    });
  }

  // --------------------------------------------------
  // SEARCH DESTINATIONS
  // --------------------------------------------------

  // Wait until the user stops typing before sending a request.
  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) _searchDestinations(query);
    });
  }

  void _searchDestinations(String query) {
    _debounce?.cancel();
    setState(() {
      _searchQuery = query.trim();

      _requestNumber++;

      if (_searchQuery.isEmpty) {
        if (_selectedCategory == 'Popular') {
          _destinationsFuture =
              _api.getFeaturedDestinations();
        } else {
          _destinationsFuture =
              _api.getDestinationsByCategory(
                _selectedCategory,
              );
        }
      } else {
        _destinationsFuture =
            _api.searchDestinations(_searchQuery);
      }
    });
  }

  // --------------------------------------------------
  // RETRY
  // --------------------------------------------------

  Future<void> _retry() async {
    setState(() {
      _requestNumber++;

      if (_searchQuery.isNotEmpty) {
        _destinationsFuture =
            _api.searchDestinations(_searchQuery);
      } else if (_selectedCategory == 'Popular') {
        _destinationsFuture =
            _api.getFeaturedDestinations();
      } else {
        _destinationsFuture =
            _api.getDestinationsByCategory(
              _selectedCategory,
            );
      }
    });

    try {
      await _destinationsFuture;
    } catch (e) {
      debugPrint('Retry error: $e');
    }
  }

  // --------------------------------------------------
  // OPEN DESTINATION DETAILS
  // --------------------------------------------------

  void _openDetails(Destination destination) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DestinationDetails(
          destination: destination,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // CATEGORY ICON
  // --------------------------------------------------

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'popular':
        return Icons.local_fire_department;

      case 'beaches':
        return Icons.beach_access;

      case 'mountains':
        return Icons.landscape;

      case 'cities':
        return Icons.location_city;

      case 'historical places':
        return Icons.account_balance;

      case 'islands':
        return Icons.sailing;

      case 'nature':
        return Icons.park;

      default:
        return Icons.explore;
    }
  }

  // --------------------------------------------------
  // DISPOSE
  // --------------------------------------------------

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _api.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    // الخلفية والـ AppBar جايين من AppTheme.light() في theme.dart
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Destinations'),
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // SEARCH BAR (شكل الـ TextField جاي من inputDecorationTheme)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 20, 16),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppTheme.hardShadow(),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                style: const TextStyle(
                  color: AppTheme.ink,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: 'Search countries, cities, places...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      _searchDestinations('');
                    },
                  ),
                ),
              ),
            ),
          ),

          // CATEGORY TITLE
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: Text(
              'Categories',
              style: TextStyle(
                color: AppTheme.ink,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // CATEGORY CHIPS
          SizedBox(
            height: 48,

            child: ListView.builder(
              scrollDirection: Axis.horizontal,

              padding: const EdgeInsets.symmetric(
                horizontal: 16,
              ),

              itemCount: _categories.length,

              itemBuilder: (context, index) {
                final category = _categories[index];

                final selected =
                    category == _selectedCategory &&
                    _searchQuery.isEmpty;

                return Padding(
                  padding: const EdgeInsets.only(
                    right: 8,
                  ),

                  child: ChoiceChip(
                    avatar: Icon(
                      _getCategoryIcon(category),
                      size: 17,
                      color: selected ? Colors.white : AppTheme.ink,
                    ),

                    label: Text(category),

                    selected: selected,

                    onSelected: (_) {
                      _loadCategory(category);
                    },

                    // باقي الستايل (الحدود، اللون البنفسجي) من chipTheme
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppTheme.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 18),

          // DESTINATIONS TITLE
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),

            child: Text(
              _searchQuery.isNotEmpty
                  ? 'Search Results'
                  : '$_selectedCategory Destinations',

              style: const TextStyle(
                color: AppTheme.ink,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // DESTINATIONS GRID
          Expanded(
            child: FutureBuilder<List<Destination>>(
              future: _destinationsFuture,

              builder: (context, snapshot) {

                // LOADING
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // ERROR
                if (snapshot.hasError) {
                  return LoadingErrorWidget(
                    message:
                        'Could not load destinations.',
                    onRetry: _retry,
                  );
                }

                // DATA
                final destinations =
                    snapshot.data ?? [];

                // EMPTY RESULT
                if (destinations.isEmpty) {
                  return LoadingErrorWidget(
                    message:
                        'No destinations found.',
                    onRetry: _retry,
                  );
                }

                // GRID
                return GridView.builder(
                  key: ValueKey(
                    '$_selectedCategory-$_searchQuery',
                  ),

                  padding: const EdgeInsets.all(16),

                  itemCount: destinations.length,

                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: Responsive.gridColumns(context),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),

                  itemBuilder: (context, index) {
                    final destination =
                        destinations[index];

                    return DestinationCard(
                      destination: destination,

                      onTap: () {
                        _openDetails(destination);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}