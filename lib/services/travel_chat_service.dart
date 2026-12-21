import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/travel_message.dart';

// Bonus - Firestore Service: مسؤول عن قراءة وإرسال رسائل الشات الجماعي.
class TravelChatService {
  // مكان الحفظ: كل رسائل الشات الجماعي في Collection واحدة اسمها travelMessages.
  final _messages = FirebaseFirestore.instance.collection('travelMessages');

  // Real-Time: متابعة أحدث 100 رسالة مرتبة من الأحدث للأقدم عن طريق snapshots.
  Stream<List<TravelMessage>> watchMessages() {
    return _messages
        .orderBy('sentAt', descending: true)
        .limit(100)
        // أي رسالة جديدة أو تغيير حالة الحفظ بيظهر للواجهة تلقائياً.
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) =>
            snapshot.docs.map(TravelMessage.fromDocument).toList());
  }

  // Upload an image to Firebase Storage and publish its URL in the chat message.
  Future<void> sendImageMessage({
    required Uint8List bytes,
    required String fileName,
    required String contentType,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Please sign in to send an image.');
    if (bytes.isEmpty) throw ArgumentError('The selected image is empty.');
    if (bytes.length > 10 * 1024 * 1024) {
      throw ArgumentError('Please choose an image smaller than 10 MB.');
    }

    final messageRef = _messages.doc();
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final storagePath = 'travelChat/${user.uid}/${messageRef.id}-$safeName';
    final storageRef = FirebaseStorage.instance.ref().child(storagePath);

    try {
      final uploaded = await storageRef.putData(
        bytes,
        SettableMetadata(contentType: contentType),
      );
      final imageUrl = await uploaded.ref.getDownloadURL();
      final name = user.displayName?.trim() ?? '';
      await messageRef.set({
        'senderId': user.uid,
        'senderName': name.isEmpty ? 'Traveler' : name,
        'text': '',
        'imageUrl': imageUrl,
        'storagePath': storagePath,
        'sentAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Avoid leaving an orphaned Storage object when publishing the message fails.
      try { await storageRef.delete(); } catch (_) {}
      rethrow;
    }
  }

  // Send Message: التأكد من المستخدم والنص ثم إضافة الرسالة إلى Firestore.
  Future<void> sendMessage(String text) async {
    final user = FirebaseAuth.instance.currentUser;
    final message = text.trim();
    // Validation: لازم المستخدم يكون مسجل دخول والرسالة غير فارغة ولا تزيد عن 500 حرف.
    if (user == null || message.isEmpty || message.length > 500) {
      throw StateError('Sign in and enter a valid message.');
    }
    final name = user.displayName?.trim() ?? '';
    // حفظ الرسالة مع ID المرسل واسمه والنص والوقت الذي يحدده السيرفر.
    await _messages.add({
      'senderId': user.uid,
      'senderName': name.isEmpty ? 'Traveler' : name,
      'text': message,
      'sentAt': FieldValue.serverTimestamp(),
    });
  }
}
