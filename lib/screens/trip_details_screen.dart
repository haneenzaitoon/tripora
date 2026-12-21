import 'package:flutter/material.dart';

import '../models/planned_trip.dart';
import '../services/planned_trip_service.dart';
import '../theme.dart';
import '../widgets/trip_panel.dart';
import '../widgets/widget.dart';
import 'create_trip_screen.dart';

// Trip Details Screen: عرض تفاصيل رحلة واحدة مع إمكانية تعديلها أو حذفها.
class TripDetailsScreen extends StatefulWidget {
  // تحديد صاحب الرحلة ورقم الرحلة المطلوبة.
  final String uid;
  final String tripId;

  const TripDetailsScreen({
    super.key,
    required this.uid,
    required this.tripId,
  });

  @override
  State<TripDetailsScreen> createState() => _TripDetailsScreenState();
}

// State: متابعة تفاصيل الرحلة وإدارة حالة الحذف.
class _TripDetailsScreenState extends State<TripDetailsScreen> {
  late final PlannedTripService _service;
  late Stream<PlannedTrip?> _trip;
  bool _deleting = false;

  // عند فتح التفاصيل نربط الشاشة بالـ Stream الخاص بالرحلة من Firestore.
  @override
  void initState() {
    super.initState();
    _service = PlannedTripService(widget.uid);
    _trip = _service.watchTrip(widget.tripId);
  }

  // Edit Trip: فتح فورم CreateTripScreen بنفس بيانات الرحلة وتأكيد نجاح التعديل عند الرجوع.
  Future<void> _edit(PlannedTrip trip) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateTripScreen(uid: widget.uid, trip: trip),
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trip updated.')),
      );
    }
  }

  // Delete Trip: طلب تأكيد المستخدم قبل حذف الرحلة من قاعدة البيانات.
  Future<void> _delete() async {
    if (_deleting) return;
    // Confirmation Dialog: اختيار Cancel لإلغاء الحذف أو Delete لتأكيده.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete trip?'),
        content: const Text('This trip will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      // تنفيذ الحذف الفعلي من Firestore ثم العودة إلى My Trips.
      await _service.deleteTrip(widget.tripId);
      if (!mounted) return;
      Navigator.pop(context);
    // Error Handling: تنبيه المستخدم لو عملية الحذف فشلت.
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete trip. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  // UI: عرض تفاصيل الرحلة وأزرار التعديل والحذف.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trip Details')),
      body: SafeArea(
        // Real-Time: تحديث التفاصيل تلقائياً عند تعديل بيانات الرحلة في Firestore.
        child: StreamBuilder<PlannedTrip?>(
          stream: _trip,
          builder: (context, snapshot) {
            if (_deleting) {
              return const Center(child: CircularProgressIndicator());
            }
            // Error / Retry: إظهار خطأ التحميل وإعادة المحاولة.
            if (snapshot.hasError) {
              return TripsError(
                message: 'Could not load trip details.',
                onRetry: () => setState(() => _trip = _service.watchTrip(widget.tripId)),
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final trip = snapshot.data;
            // Empty State: تنبيه لو الرحلة اتحذفت ولم تعد موجودة.
            if (trip == null) {
              return const Center(child: Text('This trip no longer exists.'));
            }
            final localizations = MaterialLocalizations.of(context);
            // عرض الوجهة وتاريخ البداية والنهاية والمدة في قائمة قابلة للتمرير.
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Center(child: HeaderIcon(Icons.flight_takeoff_rounded)),
                const SizedBox(height: 24),
                TripPanel(
                  color: AppTheme.mint,
                  child: Text(
                    trip.destination,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TripPanel(
                  child: Column(
                    children: [
                      _detail(Icons.calendar_today_outlined, 'Start date',
                          localizations.formatMediumDate(trip.startDate)),
                      const Divider(height: 28),
                      _detail(Icons.event_available_outlined, 'End date',
                          localizations.formatMediumDate(trip.endDate)),
                      const Divider(height: 28),
                      _detail(Icons.timelapse_rounded, 'Duration',
                          '${trip.numberOfDays} day(s)'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  // زر التعديل يستدعي _edit ويفتح فورم التعديل.
                  text: 'Edit Trip',
                  icon: Icons.edit_outlined,
                  onPressed: () => _edit(trip),
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  // زر الحذف يستدعي _delete ويفتح رسالة التأكيد.
                  text: 'Delete Trip',
                  icon: Icons.delete_outline_rounded,
                  color: AppTheme.danger,
                  onPressed: _delete,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Widget مشترك داخل الشاشة لتنسيق كل سطر من التفاصيل بنفس الشكل.
  Widget _detail(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.violet),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: AppTheme.ink)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(
                fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.ink,
              )),
            ],
          ),
        ),
      ],
    );
  }
}
