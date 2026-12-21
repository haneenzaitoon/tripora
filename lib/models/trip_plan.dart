class TripDay {
  final int day;
  final String title;
  final List<String> activities;
  final String tip;

  const TripDay({
    required this.day,
    required this.title,
    required this.activities,
    required this.tip,
  });
}

class TripPlan {
  final String destination;
  final int numberOfDays;
  final String budget;
  final String tripType;
  final List<TripDay> days;

  const TripPlan({
    required this.destination,
    required this.numberOfDays,
    required this.budget,
    required this.tripType,
    required this.days,
  });
}