import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/trip_photo.dart';

class TripMediaService {
  TripMediaService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Please sign in to upload trip photos.');
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _photos => _firestore
      .collection('users')
      .doc(_uid)
      .collection('tripPhotos');

  Stream<List<TripPhoto>> watchPhotos() {
    return _photos.orderBy('createdAt', descending: true).snapshots().map(
          (snapshot) => snapshot.docs.map(TripPhoto.fromFirestore).toList(),
        );
  }

  Future<void> uploadPhoto({
    required Uint8List bytes,
    required String fileName,
    required String contentType,
    String caption = '',
  }) async {
    if (bytes.isEmpty) throw ArgumentError('The selected image is empty.');
    if (bytes.length > 10 * 1024 * 1024) {
      throw ArgumentError('Please choose an image smaller than 10 MB.');
    }

    final id = _photos.doc().id;
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path = 'users/$_uid/tripPhotos/$id-$safeName';
    final storageRef = _storage.ref().child(path);

    final snapshot = await storageRef.putData(
      bytes,
      SettableMetadata(
        contentType: contentType,
        customMetadata: {'ownerUid': _uid},
      ),
    );
    final downloadUrl = await snapshot.ref.getDownloadURL();

    try {
      await _photos.doc(id).set({
        'downloadUrl': downloadUrl,
        'storagePath': path,
        'fileName': safeName,
        'caption': caption.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Clean up the uploaded object if saving its Firestore metadata fails.
      try { await storageRef.delete(); } catch (_) {}
      rethrow;
    }
  }

  Future<void> deletePhoto(TripPhoto photo) async {
    // Delete the Firestore record only after Storage deletion succeeds.
    await _storage.ref().child(photo.storagePath).delete();
    await _photos.doc(photo.id).delete();
  }
}
