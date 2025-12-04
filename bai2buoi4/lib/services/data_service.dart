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

  // Students
  Stream<QuerySnapshot<Map<String, dynamic>>> studentsStream() {
    return _db.collection('students').orderBy('name').snapshots();
  }

  Future<void> addStudent(Map<String, dynamic> data) async {
    await _db.collection('students').add(data);
  }

  Future<void> updateStudent(String id, Map<String, dynamic> data) async {
    await _db.collection('students').doc(id).update(data);
  }

  // Schedules
  Stream<QuerySnapshot<Map<String, dynamic>>> schedulesStream(
      String studentId) {
    if (studentId.isEmpty) {
      // For teachers: get all schedules
      return _db.collection('schedules').snapshots();
    }
    // For students: get their schedules (where their studentCode is in the studentCodes array)
    return _db
        .collection('schedules')
        .where('studentCodes', arrayContains: studentId)
        .snapshots();
  }

  Future<void> addSchedule(Map<String, dynamic> data) async {
    await _db.collection('schedules').add(data);
  }

  // Grades
  Stream<QuerySnapshot<Map<String, dynamic>>> gradesStream(String studentCode) {
    if (studentCode.isEmpty) {
      // For teachers: get all grades
      return _db.collection('grades').snapshots();
    }
    // For students: get their grades
    return _db
        .collection('grades')
        .where('studentCode', isEqualTo: studentCode)
        .snapshots();
  }

  Future<void> addGrade(Map<String, dynamic> data) async {
    await _db.collection('grades').add(data);
  }

  Future<void> updateGrade(String id, Map<String, dynamic> data) async {
    await _db.collection('grades').doc(id).update(data);
  }

  Future<void> deleteGrade(String id) async {
    await _db.collection('grades').doc(id).delete();
  }

  Future<void> updateSchedule(String id, Map<String, dynamic> data) async {
    await _db.collection('schedules').doc(id).update(data);
  }

  Future<void> deleteSchedule(String id) async {
    await _db.collection('schedules').doc(id).delete();
  }

  // Notifications
  Stream<QuerySnapshot<Map<String, dynamic>>> notificationsStream(
      String userId) {
    // Simple query without orderBy to avoid composite index requirement
    return _db
        .collection('notifications')
        .where('targetUserId', isEqualTo: userId)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> notificationsSentStream(
      String userId) {
    // Simple query without orderBy to avoid composite index requirement
    return _db
        .collection('notifications')
        .where('senderId', isEqualTo: userId)
        .snapshots();
  }

  Future<void> addNotification(Map<String, dynamic> data) async {
    await _db.collection('notifications').add(data);
  }

  Future<void> updateNotification(String id, Map<String, dynamic> data) async {
    await _db.collection('notifications').doc(id).update(data);
  }

  Future<void> deleteNotification(String id) async {
    await _db.collection('notifications').doc(id).delete();
  }
}
