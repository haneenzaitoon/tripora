import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/planned_trip.dart';
import '../services/planned_trip_service.dart';
import '../theme.dart';
import '../widgets/trip_panel.dart';
import '../widgets/widget.dart';
import 'create_trip_screen.dart';
import 'trip_details_screen.dart';
import 'travel_chat_screen.dart';

// My Trips Screen: عرض الرحلات الخاصة بالمستخدم والتنقل للإضافة والتفاصيل والشات.
class PlannedTripsScreen extends StatefulWidget {
  // Enabled only by the separate Person 3 demo entry point.
  // إظهار زر Profile في نسخة اختبار Person 3 فقط؛ الربط النهائي مسؤولية Person 5.
  final bool showProfile;

  const PlannedTripsScreen({super.key, this.showProfile = false});

  @override
  State<PlannedTripsScreen> createState() => _PlannedTripsScreenState();
}

// State: بيحتفظ برقم المستخدم والـ Stream اللي بيجيب رحلاته.
class _PlannedTripsScreenState extends State<PlannedTripsScreen> {
  late final String? _uid;
  Stream<List<PlannedTrip>>? _trips;

  // عند فتح الشاشة بنجيب UID للحساب المسجل ونبدأ تحميل رحلاته.
  @override
  void initState() {
    super.initState();
    _uid = FirebaseAuth.instance.currentUser?.uid;
    _loadTrips();
  }

  // Read Trips: ربط الشاشة بالـ Stream القادم من PlannedTripService.
  void _loadTrips() {
    if (_uid != null) _trips = PlannedTripService(_uid).watchTrips();
  }

  // Navigation: الانتقال لشاشة Create Trip وإظهار رسالة نجاح عند الرجوع بعد الحفظ.
  Future<void> _createTrip() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CreateTripScreen(uid: _uid!)),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trip saved successfully.')),
      );
    }
  }

  // UI: تصميم شاشة My Trips وتحديد حالتها حسب المستخدم والبيانات.
  @override
  Widget build(BuildContext context) {
    // لو مفيش مستخدم مسجل دخول، نعرض طلب تسجيل الدخول بدل الرحلات.
    if (_uid == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Trips')),
        body: const Center(child: Text('Please sign in to view your trips.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Trips'),
        // أزرار التنقل إلى Travel Chat وProfile عند إتاحة زر البروفايل.
        actions: [
          IconButton(
            tooltip: 'Travel chat',
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TravelChatScreen()),
            ),
          ),
          if (widget.showProfile)
            IconButton(
              tooltip: 'Profile',
              icon: const Icon(Icons.person_outline_rounded),
              onPressed: () => Navigator.pushNamed(context, '/profile'),
            ),
        ],
      ),
      body: SafeArea(
        // Real-Time Updates: بناء القائمة من الـ Stream تلقائياً بدون Refresh.
        child: StreamBuilder<List<PlannedTrip>>(
          stream: _trips,
          builder: (context, snapshot) {
            // Error / Retry: عرض رسالة خطأ وزر إعادة محاولة تحميل الرحلات.
            if (snapshot.hasError) {
              return TripsError(
                message: 'Could not load your trips.',
                onRetry: () => setState(_loadTrips),
              );
            }
            // Loading: إظهار مؤشر تحميل حتى تصل البيانات.
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final trips = snapshot.data!;
            // Empty State: إظهار No trips yet لو المستخدم معندوش رحلات.
            if (trips.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HeaderIcon(Icons.luggage_outlined),
                    SizedBox(height: 20),
                    Text('No trips yet',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800,
                            color: AppTheme.ink)),
                    SizedBox(height: 6),
                    Text('Create your first trip!'),
                  ],
                ),
              );
            }
            // ListView: عرض كل رحلة في بطاقة قابلة للتمرير حسب عدد الرحلات.
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: trips.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final trip = trips[index];
                final date = MaterialLocalizations.of(context)
                    .formatMediumDate(trip.startDate);
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  // عند الضغط على الرحلة نمرر UID ورقم الرحلة إلى Trip Details.
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TripDetailsScreen(uid: _uid, tripId: trip.id),
                    ),
                  ),
                  child: TripPanel(
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: AppTheme.yellow,
                          foregroundColor: AppTheme.ink,
                          child: Icon(Icons.flight_takeoff_rounded),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(trip.destination,
                                  style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w800,
                                    color: AppTheme.ink,
                                  )),
                              const SizedBox(height: 5),
                              Text(date, style: const TextStyle(color: AppTheme.ink)),
                              Text('${trip.numberOfDays} day(s)',
                                  style: const TextStyle(color: AppTheme.ink)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: AppTheme.violet),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      // زر Create Trip أسفل الشاشة لفتح فورم إضافة رحلة جديدة.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: PrimaryButton(
            text: 'Create Trip',
            icon: Icons.add_rounded,
            onPressed: _createTrip,
          ),
        ),
      ),
    );
  }
}
