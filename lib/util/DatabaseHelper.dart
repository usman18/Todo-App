import 'dart:async';
import 'dart:io';
import '../model/TodoItem.dart';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _db;

  final String tableItem = "items";
  final String columnId = "id";
  final String columnItemName= "itemname";
  final String columnDateCreated = "datecreated";

  // sqflite has no web implementation, so the web build keeps items in memory.
  final List<Map<String, dynamic>> _webItems = [];
  int _webNextId = 1;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get db async {
    if (_db != null) {
      return _db!;
    }

    _db = await initDb();
    return _db!;
  }

  Future<Database> initDb() async{
    Directory documentDirectory = await getApplicationDocumentsDirectory();
    String path = "${documentDirectory.path}todo_db.db";

    var db = await openDatabase(path, version:  1, onCreate: _onCreate);
    return db;
  }

  FutureOr<void> _onCreate(Database db, int version) async{
    await db.execute(
      "CREATE TABLE $tableItem ($columnId INTEGER PRIMARY KEY, $columnItemName TEXT, $columnDateCreated TEXT)"
    );
  }


  Future<int> saveItem(TodoItem item) async{
      if (kIsWeb) {
        final int id = _webNextId++;
        _webItems.add({...item.toMap(), columnId: id});
        return id;
      }
      var dbClient = await db;
      int res = await dbClient.insert(tableItem, item.toMap());
      return res;
  }

  Future<TodoItem> getItem(int id) async {
      if (kIsWeb) {
        return TodoItem.fromMap(Map.of(_webItems.firstWhere((row) => row[columnId] == id)));
      }
      var dbClient = await db;
      var result = await dbClient.rawQuery('SELECT * FROM $tableItem WHERE $columnId = $id');
      return TodoItem.fromMap(result.first);
  }

  Future<List<Map<String, dynamic>>> getAllItems() async {
      if (kIsWeb) {
        final rows = _webItems.map((row) => Map.of(row)).toList();
        rows.sort((a, b) => (b[columnId] as int).compareTo(a[columnId] as int));
        return rows;
      }
      var dbClient = await db;
      var result = await dbClient.rawQuery('SELECT * FROM $tableItem ORDER BY $columnId DESC');
      return result.toList();
  }

  Future<int> getItemsCount() async {
      if (kIsWeb) {
        return _webItems.length;
      }
      var dbClient = await db;
      return Sqflite.firstIntValue(
        await dbClient.rawQuery('SELECT COUNT(*) FROM $tableItem')
      ) ?? 0;
  }

  Future<int> deleteItem(int id) async{
      if (kIsWeb) {
        final int before = _webItems.length;
        _webItems.removeWhere((row) => row[columnId] == id);
        return before - _webItems.length;
      }
      var dbClient = await db;
      return await dbClient.delete(tableItem, where: "$columnId = ?", whereArgs: [id]);
  }

  Future<int> updateItem(TodoItem item) async {
      if (kIsWeb) {
        final int index = _webItems.indexWhere((row) => row[columnId] == item.id);
        if (index == -1) return 0;
        _webItems[index] = item.toMap();
        return 1;
      }
      var dbClient = await db;
      return await dbClient.update(tableItem, item.toMap(), where: '$columnId = ?', whereArgs: [item.id]);
  }

  Future close() async {
    if (kIsWeb) return;
    var dbClient = await db;
    return dbClient.close();
  }


}
