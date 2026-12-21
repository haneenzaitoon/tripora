import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/destination.dart';
import '../providers/navigation_provider.dart';
import '../services/destination_api.dart';
import '../theme.dart';
import '../utils/responsive.dart';
import '../widgets/widget.dart';
import '../widgets/destination_card.dart';
import '../widgets/loading_error_widget.dart';

import 'destination_details.dart';
import 'trip_planner_screen.dart';
import '../services/push_notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DestinationApi _api = DestinationApi();

  late Future<List<Destination>> _destinationsFuture;

  @override
  void initState() {
    super.initState();
    _loadDestinations();
    PushNotificationService().registerCurrentDevice().catchError((error) {
      debugPrint('Push notification setup failed: $error');
    });
  }

  void _loadDestinations() {
    _destinationsFuture = _api.getFeaturedDestinations();
  }

  Future<void> _refresh() async {
    setState(() {
      _loadDestinations();
    });

    try {
      await _destinationsFuture;
    } catch (_) {
      // FutureBuilder displays the error.
    }
  }

  void _openDestination(Destination destination) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DestinationDetails(
          destination: destination,
        ),
      ),
    );
  }

  void _openExplore() {
    context.read<NavigationProvider>().goTo(NavTab.explore);
  }

  void _openTripPlanner() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SmartTripPlannerScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // الألوان (الخلفية + الـ AppBar) جاية من AppTheme.light() في theme.dart
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore the World'),

        actions: [
          IconButton(
            tooltip: 'Search destinations',
            icon: const Icon(Icons.search),
            onPressed: _openExplore,
          ),

          IconButton(
            tooltip: 'My Favorites',
            icon: const Icon(Icons.favorite_border, color: AppTheme.danger),
            onPressed: () {
              context.read<NavigationProvider>().goTo(NavTab.favorites);
            },
          ),

          IconButton(
            tooltip: 'Smart Trip Planner',
            icon: const Icon(
              Icons.auto_awesome,
              color: AppTheme.violet,
            ),
            onPressed: _openTripPlanner,
          ),

          PopupMenuButton<String>(
            onSelected: (value) {
              context.read<NavigationProvider>().goTo(
                    value == 'profile' ? NavTab.profile : NavTab.trips,
                  );
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'trips', child: Text('My Trips & Chat')),
              PopupMenuItem(value: 'profile', child: Text('Profile')),
            ],
          ),
        ],
      ),

      body: RefreshIndicator(
        color: AppTheme.violet,
        backgroundColor: Colors.white,
        onRefresh: _refresh,

        child: FutureBuilder<List<Destination>>(
          future: _destinationsFuture,

          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 120),

                  LoadingErrorWidget(
                    message: 'Unable to load destinations.',
                    onRetry: () {
                      setState(_loadDestinations);
                    },
                  ),
                ],
              );
            }

            final destinations = snapshot.data ?? [];

            if (destinations.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 120),

                  LoadingErrorWidget(
                    message: 'No destinations found.',
                    onRetry: () {
                      setState(_loadDestinations);
                    },
                  ),
                ],
              );
            }

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),

              children: [
                _buildWelcomeSection(),

                const SizedBox(height: 22),

                _buildTripPlannerBanner(),

                const SizedBox(height: 25),

                _buildSectionHeader(),

                const SizedBox(height: 12),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),

                  itemCount: destinations.length,

                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: Responsive.gridColumns(context),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),

                  itemBuilder: (context, index) {
                    final destination = destinations[index];

                    return DestinationCard(
                      destination: destination,
                      onTap: () =>
                          _openDestination(destination),
                    );
                  },
                ),

                const SizedBox(height: 20),

                PrimaryButton(
                  text: 'Explore More Destinations',
                  icon: Icons.explore_rounded,
                  color: AppTheme.yellow,
                  textColor: AppTheme.ink,
                  onPressed: _openExplore,
                ),

                const SizedBox(height: 8),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Discover beautiful places',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w900,
            color: AppTheme.ink,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Find your next adventure around the world.',
          style: TextStyle(
            color: AppTheme.ink.withValues(alpha: 0.7),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildTripPlannerBanner() {
    // بانر بستايل الاستيكر: لون ثابت + حدود ink + ظل صلب
    return Padding(
      padding: const EdgeInsets.only(right: 4, bottom: 4),
      child: InkWell(
        onTap: _openTripPlanner,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.violet,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.ink, width: 2.5),
            boxShadow: AppTheme.hardShadow(4),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: AppTheme.yellow,
                          size: 20,
                        ),

                        SizedBox(width: 7),

                        Text(
                          'SMART TRIP PLANNER',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 12),

                    Text(
                      'Plan Your Dream Trip!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    SizedBox(height: 7),

                    Text(
                      'Create your personalized travel itinerary.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),

                    SizedBox(height: 14),

                    Text(
                      'Start Planning  →',
                      style: TextStyle(
                        color: AppTheme.yellow,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // أيقونة على شكل استيكر أصفر
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.yellow,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.ink, width: 2.5),
                ),
                child: const Icon(
                  Icons.travel_explore,
                  color: AppTheme.ink,
                  size: 40,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,

      children: [
        const Text(
          'Featured Destinations',
          style: TextStyle(
            color: AppTheme.ink,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),

        TextButton(
          onPressed: _openExplore,
          child: const Text('See All'),
        ),
      ],
    );
  }
}
