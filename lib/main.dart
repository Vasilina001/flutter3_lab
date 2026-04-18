import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'package:sqflite/sqflite.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
    
  Database db = await initDB();  // лістинг 3.13
  
  // Додавання (лістинг 3.15)
  await addUser(db, 'John Doe', 30);
  print('Додано John Doe');
  
  // Вибірка (лістинг 3.17)
  List<Map<String, dynamic>> users = await db.query('users');
  print('Всі користувачі: $users');
  
  // Оновлення (лістинг 3.19)
  await db.update('users', {'age': 35}, where: 'name = ?', whereArgs: ['John Doe']);
  print('Оновлено вік John Doe на 35');
  
  // Видалення (лістинг 3.21)
  await db.delete('users', where: 'name = ?', whereArgs: ['John Doe']);
  print('Видалено John Doe');
  
  // Перевірка що видалилось
  users = await db.query('users');
  print('Після видалення: $users');
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('SQLite CRUD')),
        body: Center(child: Text('Перевірте консоль!')),
      ),
    );
  }
}