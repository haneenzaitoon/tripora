import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/planned_trip.dart';

// Firestore Service: مسؤول عن عمليات CRUD للرحلات (إضافة وقراءة وتعديل وحذف).
class PlannedTripService {
  // رقم المستخدم الحالي عشان كل حساب يتعامل مع رحلاته الخاصة.
  final String uid;

  PlannedTripService(this.uid);

  // مكان الحفظ في Firestore: مجموعة plannedTrips داخل Document المستخدم في users.
  CollectionReference<Map<String, dynamic>> get _trips =>
      FirebaseFirestore.instance.collection('users').doc(uid).collection('plannedTrips');

  // Read + Real-Time: متابعة قائمة الرحلات مرتبة بتاريخ البداية، وإرسال قائمة جديدة عند أي تغيير.
  Stream<List<PlannedTrip>> watchTrips() {
    return _trips.orderBy('startDate').snapshots().map(
          (snapshot) => snapshot.docs.map(PlannedTrip.fromDocument).toList(),
        );
  }

  // Read: متابعة تفاصيل رحلة برقمها لحظياً؛ لو اتحذفت تكون القيمة null.
  Stream<PlannedTrip?> watchTrip(String id) {
    return _trips.doc(id).snapshots().map(
          (doc) => doc.exists ? PlannedTrip.fromDocument(doc) : null,
        );
  }

  // Create / Update: لو الـ ID فاضي نضيف رحلة جديدة، ولو موجود نعدل الرحلة نفسها.
  Future<void> saveTrip(PlannedTrip trip) async {
    if (trip.id.isEmpty) {
      // Create: إضافة Document جديد في Firestore وتوليد ID تلقائياً.
      await _trips.add(trip.toMap());
    } else {
      // Update: تحديث بيانات الـ Document الموجود بنفس ID.
      await _trips.doc(trip.id).update(trip.toMap());
    }
  }

  // Delete: حذف Document الرحلة من Firestore باستخدام رقمها.
  Future<void> deleteTrip(String id) => _trips.doc(id).delete();
}
