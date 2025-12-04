import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> restaurantsStream() {
    return _db.collection('restaurants').orderBy('name').snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> reviewsFor(String restaurantId) {
    return _db.collection('reviews')
      .where('restaurantId', isEqualTo: restaurantId)
      .orderBy('createdAt', descending: true)
      .snapshots();
  }

  Future<void> addReview({
    required String restaurantId,
    required String userId,
    required double rating,
    required String comment,
    String? imageUrl,
  }) async {
    await _db.collection('reviews').add({
      'restaurantId': restaurantId,
      'userId': userId,
      'rating': rating,
      'comment': comment,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
