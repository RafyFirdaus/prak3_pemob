import 'package:cloud_firestore/cloud_firestore.dart';

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.isDone,
    this.timestamp,
  });
  final String id;
  final String title;
  final bool isDone;
  final DateTime? timestamp;

  factory Task.fromDoc(String id, Map<String, dynamic> data) => Task(
    id: id,
    title: data['title'] as String? ?? '',
    isDone: data['isDone'] as bool? ?? false,
    timestamp: (data['timestamp'] as Timestamp?)?.toDate(),
  );
}

class FirestoreService {
  FirestoreService(String uid)
    : tasks = FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('tasks');
  final CollectionReference<Map<String, dynamic>> tasks;
  Stream<List<Task>> getTasks() => tasks
      .orderBy('timestamp', descending: true)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => Task.fromDoc(doc.id, doc.data()))
            .toList(),
      );
  Future<void> add(String title) async => tasks.add({
    'title': title,
    'isDone': false,
    'timestamp': FieldValue.serverTimestamp(),
  });
  Future<void> edit(String id, String title) =>
      tasks.doc(id).update({'title': title});
  Future<void> toggle(String id, bool value) =>
      tasks.doc(id).update({'isDone': value});
  Future<void> delete(String id) => tasks.doc(id).delete();
}
