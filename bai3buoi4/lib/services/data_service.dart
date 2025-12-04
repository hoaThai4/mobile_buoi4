import 'package:cloud_firestore/cloud_firestore.dart';

class DataService {
  final _db = FirebaseFirestore.instance;

  // Users
  Stream<DocumentSnapshot<Map<String, dynamic>>> userStream(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> usersStream() {
    return _db.collection('users').orderBy('name').snapshots();
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  // Books
  Stream<QuerySnapshot<Map<String, dynamic>>> booksStream() {
    return _db.collection('books').orderBy('title').snapshots();
  }

  Future<void> addBook(Map<String, dynamic> data) async {
    await _db.collection('books').add(data);
  }

  Future<void> updateBook(String id, Map<String, dynamic> data) async {
    await _db.collection('books').doc(id).update(data);
  }

  Future<void> deleteBook(String id) async {
    await _db.collection('books').doc(id).delete();
  }

  Future<void> seedFamousBooks() async {
    // Add a small curated list if empty
    final existing = await _db.collection('books').limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = _db.batch();
    final now = FieldValue.serverTimestamp();
    final books = [
      {
        'title': 'To Kill a Mockingbird',
        'author': 'Harper Lee',
        'description': 'A timeless novel of racial injustice and moral growth.',
        'category': 'Văn học',
        'coverUrl': 'https://covers.openlibrary.org/b/isbn/9780061120084-L.jpg',
        'available': true,
        'createdAt': now,
      },
      {
        'title': '1984',
        'author': 'George Orwell',
        'description':
            'Dystopian classic about surveillance and totalitarianism.',
        'category': 'Khoa học viễn tưởng',
        'coverUrl': 'https://covers.openlibrary.org/b/isbn/9780451524935-L.jpg',
        'available': true,
        'createdAt': now,
      },
      {
        'title': 'The Great Gatsby',
        'author': 'F. Scott Fitzgerald',
        'description': 'A portrait of the Jazz Age and the American Dream.',
        'category': 'Văn học',
        'coverUrl': 'https://covers.openlibrary.org/b/isbn/9780743273565-L.jpg',
        'available': true,
        'createdAt': now,
      },
      {
        'title': 'Sapiens',
        'author': 'Yuval Noah Harari',
        'description': 'A brief history of humankind.',
        'category': 'Khoa học',
        'coverUrl': 'https://covers.openlibrary.org/b/isbn/9780062316110-L.jpg',
        'available': true,
        'createdAt': now,
      },
      {
        'title': 'Atomic Habits',
        'author': 'James Clear',
        'description':
            'An easy & proven way to build good habits and break bad ones.',
        'category': 'Kỹ năng',
        'coverUrl': 'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg',
        'available': true,
        'createdAt': now,
      },
    ];

    for (final b in books) {
      final ref = _db.collection('books').doc();
      batch.set(ref, b);
    }
    await batch.commit();
  }

  // Loans
  Stream<QuerySnapshot<Map<String, dynamic>>> loansStream(String userId) {
    if (userId.isEmpty) {
      // For librarians: get all loans
      return _db.collection('loans').snapshots();
    }
    // For users: get their loans
    return _db
        .collection('loans')
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  Future<void> addLoan(Map<String, dynamic> data) async {
    await _db.collection('loans').add(data);
  }

  Future<void> updateLoan(String id, Map<String, dynamic> data) async {
    await _db.collection('loans').doc(id).update(data);
  }

  // Notifications
  Stream<QuerySnapshot<Map<String, dynamic>>> notificationsStream(
    String userId,
  ) {
    // Simple query without orderBy to avoid composite index requirement
    return _db
        .collection('notifications')
        .where('targetUserId', isEqualTo: userId)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> notificationsSentStream(
    String userId,
  ) {
    // Simple query without orderBy to avoid composite index requirement
    return _db
        .collection('notifications')
        .where('senderId', isEqualTo: userId)
        .snapshots();
  }

  Future<void> addNotification(Map<String, dynamic> data) async {
    await _db.collection('notifications').add(data);
  }
}
