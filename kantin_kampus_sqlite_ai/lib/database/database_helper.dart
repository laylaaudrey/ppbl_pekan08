
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/pesanan.dart';

class DatabaseHelper {
  // Singleton
  static final DatabaseHelper instance =
      DatabaseHelper._internal();

  DatabaseHelper._internal();

  Future<Database>? _database;

  // Getter database
  Future<Database> get database {
    return _database ??= _initDatabase();
  }

  // Inisialisasi database
  Future<Database> _initDatabase() async {
    final String path;

    if (kIsWeb) {
      path = 'kantin_kampus.db';
    } else {
      final databasePath = await getDatabasesPath();

      path = join(
        databasePath,
        'kantin_kampus.db',
      );
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Membuat tabel pesanan
  Future<void> _onCreate(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE pesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ringkasan_item TEXT NOT NULL,
        total_item INTEGER NOT NULL,
        total_harga REAL NOT NULL,
        tanggal TEXT NOT NULL
      )
    ''');
  }

  // CREATE
  Future<int> tambahPesanan(
    Pesanan pesanan,
  ) async {
    final db = await database;

    return await db.insert(
      'pesanan',
      pesanan.toMap(),
    );
  }

  // READ
  Future<List<Pesanan>> ambilSemuaPesanan() async {
    final db = await database;

    final List<Map<String, dynamic>> hasil =
        await db.query(
      'pesanan',
      orderBy: 'id DESC',
    );

    return hasil.map(
      (map) => Pesanan.fromMap(map),
    ).toList();
  }

  // UPDATE
  Future<int> ubahPesanan(
    int id,
    int totalItem,
  ) async {
    final db = await database;

    return await db.update(
      'pesanan',
      {
        'total_item': totalItem,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE
  Future<int> hapusPesanan(int id) async {
    final db = await database;

    return await db.delete(
      'pesanan',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
