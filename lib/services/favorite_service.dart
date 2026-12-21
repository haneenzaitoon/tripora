import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/destination.dart';
import '../models/favorite_destination.dart';

class FavoriteService {
  FavoriteService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Please sign in to use Favorites.');
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _favorites =>
      _firestore.collection('users').doc(_uid).collection('favorites');

  String documentIdFor(Destination destination) {
    if (destination.id != 0) return destination.id.toString();
    return destination.title
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-');
  }

  Stream<bool> watchIsFavorite(Destination destination) {
    final id = documentIdFor(destination);
    return _favorites.doc(id).snapshots().map((doc) => doc.exists);
  }

  Stream<List<FavoriteDestination>> watchFavorites() {
    return _favorites.orderBy('savedAt', descending: true).snapshots().map(
          (snapshot) => snapshot.docs
              .map(FavoriteDestination.fromFirestore)
              .toList(),
        );
  }

  Future<void> addFavorite(Destination destination) async {
    final id = documentIdFor(destination);
    await _favorites.doc(id).set({
      'destinationId': destination.id,
      'title': destination.title,
      'description': destination.description,
      'imageUrl': destination.imageUrl,
      'pageUrl': destination.pageUrl,
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFavorite(Destination destination) async {
    await _favorites.doc(documentIdFor(destination)).delete();
  }

  Future<void> toggleFavorite(
    Destination destination, {
    required bool currentlyFavorite,
  }) async {
    if (currentlyFavorite) {
      await removeFavorite(destination);
    } else {
      await addFavorite(destination);
    }
  }
}
