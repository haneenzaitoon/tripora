import 'package:cloud_firestore/cloud_firestore.dart';

// Model الرسالة: بيجمع بيانات رسالة واحدة عشان نعرضها في الشات.
class TravelMessage {
  // بيانات الرسالة: رقم واسم المرسل والنص ووقت الإرسال وحالة الحفظ.
  final String senderId;
  final String senderName;
  final String text;
  final DateTime? sentAt;
  final bool pending;
  final String imageUrl;
  final String storagePath;

  // Constructor لإنشاء Object فيه كل بيانات الرسالة.
  const TravelMessage({
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.sentAt,
    required this.pending,
    this.imageUrl = '',
    this.storagePath = '',
  });

  // تحويل رسالة Firestore إلى Object من نوع TravelMessage؛ وقت الإرسال قد يكون غير متاح أثناء الحفظ.
  factory TravelMessage.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final timestamp = data['sentAt'];
    return TravelMessage(
      senderId: data['senderId'] as String,
      senderName: data['senderName'] as String,
      text: data['text'] as String,
      sentAt: timestamp is Timestamp ? timestamp.toDate() : null,
      // نعرف هل الرسالة لسه مستنية تأكيد الحفظ من السيرفر.
      pending: doc.metadata.hasPendingWrites,
      imageUrl: data['imageUrl'] as String? ?? '',
      storagePath: data['storagePath'] as String? ?? '',
    );
  }
}
