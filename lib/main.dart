import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: TodoScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ==================== БАЗА ДАНИХ ====================
class DatabaseHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    Directory dir = await getApplicationDocumentsDirectory();
    _db = await openDatabase(
      '${dir.path}/todos.db',
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE todos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            isDone INTEGER DEFAULT 0
          )
        ''');
      },
    );
    return _db!;
  }

  Future<List<Map<String, dynamic>>> getTodos() async {
    return await (await db).query('todos', orderBy: 'id DESC');
  }

  Future<void> addTodo(String title) async {
    await (await db).insert('todos', {'title': title});
  }

  Future<void> updateTodo(int id, int isDone) async {
    await (await db).update('todos', {'isDone': isDone}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteTodo(int id) async {
    await (await db).delete('todos', where: 'id = ?', whereArgs: [id]);
  }
}

// ==================== ГОЛОВНИЙ ЕКРАН ====================
class TodoScreen extends StatefulWidget {
  @override
  _TodoScreenState createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  List<Map<String, dynamic>> _todos = [];
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final todos = await _db.getTodos();
    setState(() => _todos = todos);
  }

  Future<void> _addTodo() async {
    if (_controller.text.trim().isEmpty) return;
    await _db.addTodo(_controller.text.trim());
    _controller.clear();
    _loadTodos();
  }

  Future<void> _toggleDone(int id, int isDone) async {
    await _db.updateTodo(id, isDone == 0 ? 1 : 0);
    _loadTodos();
  }

  Future<void> _deleteTodo(int id) async {
    await _db.deleteTodo(id);
    _loadTodos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('To-Do List'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Поле для додавання
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Нове завдання...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addTodo,
                  child: Text('Додати'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                ),
              ],
            ),
          ),
          // Список завдань
          Expanded(
            child: _todos.isEmpty
                ? Center(child: Text('Немає завдань'))
                : ListView.builder(
                    itemCount: _todos.length,
                    itemBuilder: (context, index) {
                      final todo = _todos[index];
                      return ListTile(
                        leading: Checkbox(
                          value: todo['isDone'] == 1,
                          onChanged: (_) => _toggleDone(todo['id'], todo['isDone']),
                        ),
                        title: Text(
                          todo['title'],
                          style: TextStyle(
                            decoration: todo['isDone'] == 1
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteTodo(todo['id']),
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