import 'package:flutter/material.dart';

import '../models/trip_plan.dart';
import '../services/trip_storage_service.dart';

class MyTripsScreen extends StatefulWidget {
  const MyTripsScreen({super.key});

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  final TripStorageService _storage = TripStorageService();

  late Future<List<TripPlan>> _tripsFuture;

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  void _loadTrips() {
    _tripsFuture = _storage.getSavedTrips();
  }

  Future<void> _deleteTrip(int index) async {
    await _storage.deleteTrip(index);

    setState(() {
      _loadTrips();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Saved Trips'),
      ),
      body: FutureBuilder<List<TripPlan>>(
        future: _tripsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Something went wrong.'),
            );
          }

          final trips = snapshot.data ?? [];

          if (trips.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.luggage_outlined,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'No saved trips yet!',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: trips.length,
            itemBuilder: (context, index) {
              final trip = trips[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.flight_takeoff),
                  ),
                  title: Text(trip.destination),
                  subtitle: Text(
                    '${trip.numberOfDays} Days • '
                    '${trip.tripType} • ${trip.budget}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    onPressed: () => _deleteTrip(index),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SavedTripDetailsScreen(
                          trip: trip,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class SavedTripDetailsScreen extends StatelessWidget {
  final TripPlan trip;

  const SavedTripDetailsScreen({
    super.key,
    required this.trip,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(trip.destination),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            trip.destination,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text('${trip.numberOfDays} Days • ${trip.tripType}'),
          const SizedBox(height: 20),

          ...trip.days.map((day) {
            return Card(
              margin: const EdgeInsets.only(bottom: 15),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Day ${day.day}: ${day.title}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...day.activities.map(
                      (activity) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text('• $activity'),
                      ),
                    ),
                    const Divider(),
                    Text('Tip: ${day.tip}'),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}