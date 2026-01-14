//import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class TaskListScreen extends StatefulWidget {
  @override
  _TaskListScreenState createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final FirestoreService _fs = FirestoreService();
  final AuthService _auth = AuthService();
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _authorController = TextEditingController();

  /* ******************************************************************* */
  /// Parte I
  List<Map<String, dynamic>> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final snap = await _fs.getTasks();
    setState(() {
      _tasks = snap.docs.map((d) {
        final m = d.data();
        return {'id': d.id, ...m};
      }).toList();
    });
  }

  Future<void> _toggleComplete(int index) async {
    final item = _tasks[index];
    final current = (item['completed'] ?? false) as bool;
    await _fs.updateTask(item['id'], {'completed': !current});
    setState(() {
      _tasks[index] = {...item, 'completed': !current};
    });
  }

  Future<void> _deleteTask(int index) async {
    final item = _tasks[index];
    await _fs.deleteTask(item['id']);
    setState(() {
      _tasks.removeAt(index);
    });
  }

  Future<void> _addTask() async {
    final task = _controller.text.trim();
    if (task.isEmpty) return;
    final author = _authorController.text.trim();
    final docRef = await _fs.addTask(task, author);
    _controller.clear();
    setState(() {
      _tasks.add({
        'id': docRef.id,
        'task': task,
        'author': author,
        'completed': false,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Task Manager - BIP'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async => await _auth.signOut(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8),
            child: Column(
              children: [
                TextField(
                  controller: _authorController,
                  decoration: InputDecoration(hintText: 'Author'),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: InputDecoration(hintText: 'Enter new task'),
                        onSubmitted: (_) => _addTask(),
                      ),
                    ),
                    SizedBox(width: 8),
                    ElevatedButton(onPressed: _addTask, child: Text('Add')),
                  ],
                ),
              ],
            ),
          ),
          /* ******************************************************************* */
          Expanded(
            child: ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final data = _tasks[index];
                final completed = data['completed'] ?? false;
                final task = data['task'] ?? '';

                return ListTile(
                  title: Text(
                    task,
                    style: TextStyle(
                      decoration: completed ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Text("Author: ${data['author'] ?? 'Unknown'}"),
                  leading: Checkbox(
                    value: completed,
                    onChanged: (_) => _toggleComplete(index),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _deleteTask(index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
