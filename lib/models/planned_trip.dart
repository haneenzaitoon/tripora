import 'package:cloud_firestore/cloud_firestore.dart';

// Model الرحلة: بيجمع بيانات رحلة واحدة في Object عشان نستخدمها في الشاشات والحفظ.
class PlannedTrip {
  // البيانات الأساسية: رقم الرحلة، الوجهة، تاريخ البداية وعدد الأيام.
  final String id;
  final String destination;
  final DateTime startDate;
  final int numberOfDays;

  // Constructor لاستقبال البيانات، و id فاضي لو دي رحلة جديدة.
  const PlannedTrip({
    this.id = '',
    required this.destination,
    required this.startDate,
    required this.numberOfDays,
  });

  // Store a calendar date in UTC so it does not shift with time zones.
  // حساب تاريخ النهاية: تاريخ البداية + عدد الأيام - 1 لأن يوم البداية محسوب.
  DateTime get endDate =>
      DateTime.utc(startDate.year, startDate.month, startDate.day + numberOfDays - 1);

  // Read من Firestore: تحويل الـ Document المحفوظ إلى Object من نوع PlannedTrip.
  factory PlannedTrip.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return PlannedTrip(
      id: doc.id,
      destination: data['destination'] as String,
      startDate: (data['startDate'] as Timestamp).toDate().toUtc(),
      numberOfDays: data['numberOfDays'] as int,
    );
  }

  // Write إلى Firestore: تحويل بيانات الرحلة إلى Map، والتاريخ إلى Timestamp.
  Map<String, dynamic> toMap() => {
        'destination': destination,
        'startDate': Timestamp.fromDate(
          DateTime.utc(startDate.year, startDate.month, startDate.day),
        ),
        'numberOfDays': numberOfDays,
      };
}
