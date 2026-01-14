import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<QuerySnapshot<Map<String, dynamic>>> getTasks() async {
    return await _db.collection('tasks').get();
  }

  Future<DocumentReference> addTask(String task, String author) async {
    return await _db.collection('tasks').add({
      'task': task,
      'author': author,
      'completed': false,
      'timestamp': Timestamp.now(),
    });
  }

  Future<void> updateTask(String id, Map<String, dynamic> data) async {
    return await _db.collection('tasks').doc(id).update(data);
  }

  Future<void> deleteTask(String id) async =>
      await _db.collection('tasks').doc(id).delete();
}
