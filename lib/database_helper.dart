import 'package:sqflite/sqflite.dart';

Future<Database> initDB() async {
  return openDatabase(
    'users.db',
    version: 1,
    onCreate: (db, version) {
      db.execute('CREATE TABLE users (id INTEGER PRIMARY KEY, name TEXT, age INTEGER)');
    },
  );
}

Future<void> addUser(Database db, String name, int age) async {
  await db.insert('users', {'name': name, 'age': age});
}