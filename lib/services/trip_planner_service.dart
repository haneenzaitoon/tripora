import '../models/trip_plan.dart';

class TripPlannerService {
  static const Map<String, List<Map<String, dynamic>>> _activities = {
    'Adventure': [
      {
        'title': 'Explore the Outdoors',
        'activities': [
          'Start your day with a nature walk.',
          'Try an outdoor adventure activity.',
          'Enjoy the sunset at a scenic location.',
        ],
        'tip': 'Wear comfortable shoes and carry water.',
      },
      {
        'title': 'Discover New Adventures',
        'activities': [
          'Visit a famous natural attraction.',
          'Try hiking or cycling.',
          'Enjoy a local outdoor experience.',
        ],
        'tip': 'Check activity availability before visiting.',
      },
      {
        'title': 'Enjoy the Final Adventure',
        'activities': [
          'Visit a beautiful viewpoint.',
          'Explore a local nature area.',
          'Take photos and enjoy your last evening.',
        ],
        'tip': 'Keep some free time for unexpected discoveries.',
      },
    ],
    'Relaxation': [
      {
        'title': 'A Relaxing Start',
        'activities': [
          'Enjoy a calm breakfast.',
          'Visit a peaceful beach or garden.',
          'Spend the afternoon relaxing.',
        ],
        'tip': 'Avoid overloading your schedule.',
      },
      {
        'title': 'Wellness and Leisure',
        'activities': [
          'Visit a spa or wellness center.',
          'Enjoy a relaxing lunch.',
          'Explore a quiet local area.',
        ],
        'tip': 'Book wellness activities in advance.',
      },
      {
        'title': 'A Peaceful Day',
        'activities': [
          'Enjoy a slow morning.',
          'Visit a scenic place.',
          'Have dinner at a local restaurant.',
        ],
        'tip': 'Leave enough time to rest.',
      },
    ],
    'Historical': [
      {
        'title': 'Discover History',
        'activities': [
          'Visit a famous historical landmark.',
          'Explore a local museum.',
          'Learn about the destination history.',
        ],
        'tip': 'Check museum opening hours before visiting.',
      },
      {
        'title': 'Explore Culture',
        'activities': [
          'Visit an old town or heritage district.',
          'Explore historical architecture.',
          'Try traditional local food.',
        ],
        'tip': 'Consider taking a guided tour.',
      },
      {
        'title': 'The Historical Highlights',
        'activities': [
          'Visit another important monument.',
          'Explore local cultural attractions.',
          'Shop for traditional souvenirs.',
        ],
        'tip': 'Bring a camera and comfortable shoes.',
      },
    ],
    'Shopping': [
      {
        'title': 'Shopping Experience',
        'activities': [
          'Visit a popular shopping district.',
          'Explore local markets.',
          'Enjoy lunch at a nearby cafe.',
        ],
        'tip': 'Compare prices before buying.',
      },
      {
        'title': 'Local Markets',
        'activities': [
          'Discover traditional markets.',
          'Shop for local products.',
          'Explore nearby cafes and restaurants.',
        ],
        'tip': 'Keep some budget for souvenirs.',
      },
      {
        'title': 'Final Shopping Day',
        'activities': [
          'Visit a shopping mall.',
          'Buy any remaining souvenirs.',
          'Enjoy a relaxing final dinner.',
        ],
        'tip': 'Check baggage limits before shopping.',
      },
    ],
  };

  static TripPlan generatePlan({
    required String destination,
    required int numberOfDays,
    required String budget,
    required String tripType,
  }) {
    final templates = _activities[tripType] ?? _activities['Adventure']!;

    final List<TripDay> days = [];

    for (int i = 0; i < numberOfDays; i++) {
      final template = templates[i % templates.length];

      days.add(
        TripDay(
          day: i + 1,
          title: template['title'] as String,
          activities: List<String>.from(
            template['activities'] as List,
          ),
          tip: template['tip'] as String,
        ),
      );
    }

    return TripPlan(
      destination: destination,
      numberOfDays: numberOfDays,
      budget: budget,
      tripType: tripType,
      days: days,
    );
  }
}