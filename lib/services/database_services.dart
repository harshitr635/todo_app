import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../model/todo_model.dart';

class DatabaseServices {
  final CollectionReference todoCollection =
      FirebaseFirestore.instance.collection("todos");

  User? user = FirebaseAuth.instance.currentUser;

  Future<DocumentReference> addTodoTask(String title, String description)async{
    return await todoCollection.add({
      'uid' : user!.uid,
      'title' : title,
      'description': description,
      'completed': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
  //update task
  Future<void> updateTodo(String id, String title, String description) async {
    final updatetodoCollection =
        FirebaseFirestore.instance.collection("todos").doc(id);

    return await updatetodoCollection.update({
      'title': title,
      'description': description,
    });
  }

  //update status
  Future<void> updateTodoStatus(String id, bool completed) async {
    return await todoCollection.doc(id).update({'completed': completed});
  }
  //delete status
  Future<void> deleteTodo(String id) async {
    return await todoCollection.doc(id).delete();
  }

  //pending task
  Stream<List<Todo>> get todos{
    return todoCollection.where('uid', isEqualTo: user!.uid).where('completed', isEqualTo:
    false).snapshots().map(_todoListFromSnapshots);
  }
  //completed task
  Stream<List<Todo>> get completedtodos{
    return todoCollection.where('uid', isEqualTo: user!.uid).where('completed', isEqualTo:
    true).snapshots().map(_todoListFromSnapshots);
  }

  List<Todo> _todoListFromSnapshot(QuerySnapshot snapshot){
    return snapshot.docs.map((doc){
      return Todo(
          id: doc.id,
          title: doc['title'] ?? '',
          description: doc['description'] ?? '',
          completed: doc['completed'] ?? false,
          timestamp: doc['createdAt'] ?? '');
    }).toList();
  }
}