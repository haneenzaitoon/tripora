import 'package:cloud_firestore/cloud_firestore.dart';

import 'destination.dart';

/// A destination saved by one signed-in Tripora user.
class FavoriteDestination {
  final String id;
  final Destination destination;
  final DateTime? savedAt;

  const FavoriteDestination({
    required this.id,
    required this.destination,
    this.savedAt,
  });

  factory FavoriteDestination.fromMap(
    String documentId,
    Map<String, dynamic> map,
  ) {
    final savedAtValue = map['savedAt'];
    final savedAt = savedAtValue is Timestamp
        ? savedAtValue.toDate()
        : savedAtValue is DateTime
            ? savedAtValue
            : null;

    return FavoriteDestination(
      id: documentId,
      destination: Destination(
        id: (map['destinationId'] as num?)?.toInt() ?? 0,
        title: map['title'] as String? ?? 'Unknown destination',
        description: map['description'] as String? ?? '',
        imageUrl: map['imageUrl'] as String? ?? '',
        pageUrl: map['pageUrl'] as String? ?? '',
      ),
      savedAt: savedAt,
    );
  }

  factory FavoriteDestination.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) => FavoriteDestination.fromMap(doc.id, doc.data());

  Map<String, dynamic> toMap(Destination destination) => {
        'destinationId': destination.id,
        'title': destination.title,
        'description': destination.description,
        'imageUrl': destination.imageUrl,
        'pageUrl': destination.pageUrl,
        'savedAt': FieldValue.serverTimestamp(),
      };
}
