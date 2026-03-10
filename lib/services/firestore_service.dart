import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/todo_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String collectionPath = 'tasks';

  // Add Task
  Future<void> addTask(Todo todo) async {
    await _db.collection(collectionPath).add(todo.toMap());
  }

  // Update Task
  Future<void> updateTask(Todo todo) async {
    await _db.collection(collectionPath).doc(todo.id).update(todo.toMap());
  }

  // Delete Task
  Future<void> deleteTask(String id) async {
    await _db.collection(collectionPath).doc(id).delete();
  }

  // Stream of Tasks for a specific user
  Stream<List<Todo>> getTodos(String userId) {
    return _db
        .collection(collectionPath)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final todos = snapshot.docs
              .map((doc) => Todo.fromFirestore(doc))
              .toList();
          // Sort client-side to avoid needing a Firestore composite index
          todos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return todos;
        });
  }

  // Toggle completed status
  Future<void> toggleComplete(String id, bool isCompleted) async {
    await _db.collection(collectionPath).doc(id).update({
      'isCompleted': isCompleted,
    });
  }
}
