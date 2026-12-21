import 'package:cloud_firestore/cloud_firestore.dart';

class TripPhoto {
  final String id;
  final String downloadUrl;
  final String storagePath;
  final String fileName;
  final String caption;
  final DateTime? createdAt;

  const TripPhoto({
    required this.id,
    required this.downloadUrl,
    required this.storagePath,
    required this.fileName,
    this.caption = '',
    this.createdAt,
  });

  factory TripPhoto.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final timestamp = data['createdAt'];
    return TripPhoto(
      id: doc.id,
      downloadUrl: data['downloadUrl'] as String? ?? '',
      storagePath: data['storagePath'] as String? ?? '',
      fileName: data['fileName'] as String? ?? 'trip-photo',
      caption: data['caption'] as String? ?? '',
      createdAt: timestamp is Timestamp ? timestamp.toDate() : null,
    );
  }
}
