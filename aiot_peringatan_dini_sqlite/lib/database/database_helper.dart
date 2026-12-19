import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/pembacaan_sensor.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  static const namaTabel = 'pembacaan_sensor';
  static const createTable = '''
    CREATE TABLE pembacaan_sensor (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      jenis_sensor TEXT NOT NULL,
      nilai REAL NOT NULL CHECK(nilai >= 0),
      lokasi_pos TEXT NOT NULL,
      waktu TEXT NOT NULL
    )
  ''';

  Future<Database>? _database;
  Future<Database> get database => _database ??= _bukaDatabase();

  Future<Database> _bukaDatabase() async {
    try {
      final path = kIsWeb ? 'aiot_peringatan_dini.db' :
          p.join(await getDatabasesPath(), 'aiot_peringatan_dini.db');
      return await openDatabase(path, version: 1, onCreate: _onCreate);
    } catch (_) {
      _database = null; // Izinkan mencoba kembali jika gagal.
      rethrow;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(createTable);
    await db.execute('CREATE INDEX idx_sensor_waktu ON pembacaan_sensor(waktu, id)');
  }

  // CREATE: satu pembacaan baru = satu baris.
  Future<int> tambahPembacaan(PembacaanSensor sensor) async {
    if (!sensor.nilai.isFinite || sensor.nilai < 0 || sensor.lokasiPos.trim().isEmpty) {
      throw ArgumentError('Nilai atau lokasi tidak valid');
    }
    final db = await database;
    final data = sensor.toMap()..remove('id');
    return db.insert(namaTabel, data);
  }

  // READ: waktu terbaru, ID sebagai pemecah seri.
  Future<List<PembacaanSensor>> ambilSemuaPembacaan() async {
    final db = await database;
    final rows = await db.query(namaTabel, orderBy: 'waktu DESC, id DESC');
    return rows.map(PembacaanSensor.fromMap).toList();
  }

  // UPDATE: hanya nilai pada ID yang dipilih.
  Future<int> ubahPembacaan(int id, double nilai) async {
    if (!nilai.isFinite || nilai < 0) throw ArgumentError('Nilai tidak valid');
    final db = await database;
    return db.update(namaTabel, {'nilai': nilai},
        where: 'id = ?', whereArgs: [id]);
  }

  // DELETE: hanya baris dengan ID yang dipilih.
  Future<int> hapusPembacaan(int id) async {
    final db = await database;
    return db.delete(namaTabel, where: 'id = ?', whereArgs: [id]);
  }
}
