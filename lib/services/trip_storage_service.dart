import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip_plan.dart';

class TripStorageService {
  // Separate local trips for each signed-in account.
  String get _storageKey =>
      'saved_trips_${FirebaseAuth.instance.currentUser?.uid ?? 'guest'}';

  Future<List<TripPlan>> getSavedTrips() async {
    final prefs = await SharedPreferences.getInstance();

    final savedData = prefs.getString(_storageKey);

    if (savedData == null || savedData.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(savedData);

      return decoded.map((item) {
        final map = Map<String, dynamic>.from(item);

        return TripPlan(
          destination: map['destination'] as String,
          numberOfDays: map['numberOfDays'] as int,
          budget: map['budget'] as String,
          tripType: map['tripType'] as String,
          days: (map['days'] as List).map((day) {
            final dayMap = Map<String, dynamic>.from(day);

            return TripDay(
              day: dayMap['day'] as int,
              title: dayMap['title'] as String,
              activities: List<String>.from(
                dayMap['activities'] as List,
              ),
              tip: dayMap['tip'] as String,
            );
          }).toList(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTrip(TripPlan plan) async {
    final prefs = await SharedPreferences.getInstance();

    final trips = await getSavedTrips();

    final tripData = {
      'destination': plan.destination,
      'numberOfDays': plan.numberOfDays,
      'budget': plan.budget,
      'tripType': plan.tripType,
      'days': plan.days.map((day) {
        return {
          'day': day.day,
          'title': day.title,
          'activities': day.activities,
          'tip': day.tip,
        };
      }).toList(),
    };

    final allTrips = [
      ...trips.map((trip) => {
        'destination': trip.destination,
        'numberOfDays': trip.numberOfDays,
        'budget': trip.budget,
        'tripType': trip.tripType,
        'days': trip.days.map((day) => {
          'day': day.day,
          'title': day.title,
          'activities': day.activities,
          'tip': day.tip,
        }).toList(),
      }),
      tripData,
    ];

    await prefs.setString(
      _storageKey,
      jsonEncode(allTrips),
    );
  }

  Future<void> deleteTrip(int index) async {
    final prefs = await SharedPreferences.getInstance();

    final trips = await getSavedTrips();

    if (index < 0 || index >= trips.length) {
      return;
    }

    trips.removeAt(index);

    final allTrips = trips.map((trip) {
      return {
        'destination': trip.destination,
        'numberOfDays': trip.numberOfDays,
        'budget': trip.budget,
        'tripType': trip.tripType,
        'days': trip.days.map((day) => {
          'day': day.day,
          'title': day.title,
          'activities': day.activities,
          'tip': day.tip,
        }).toList(),
      };
    }).toList();

    await prefs.setString(
      _storageKey,
      jsonEncode(allTrips),
    );
  }
}