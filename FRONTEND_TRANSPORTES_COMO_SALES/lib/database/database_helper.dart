import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static const String _dbName = 'transportes_local.db';
  static const int _version = 2;

  static const String tableHistorial = 'historial_pagos';
  static const String tablePendientes = 'compras_pendientes';

  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), _dbName);

    return await openDatabase(
      path,
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await _crearTablaHistorial(db);
    await _crearTablaPendientes(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _crearTablaPendientes(db);

      await _safeAlter(
        db,
        "ALTER TABLE historial_pagos ADD COLUMN sincronizado INTEGER DEFAULT 1",
      );

      await _safeAlter(
        db,
        "ALTER TABLE historial_pagos ADD COLUMN codigo_operacion TEXT",
      );
    }
  }

  Future<void> _crearTablaHistorial(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS historial_pagos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pago_id INTEGER,
        reserva_id INTEGER,
        pasajero TEXT,
        dni TEXT,
        ruta TEXT,
        asiento TEXT,
        metodo TEXT,
        monto REAL,
        estado TEXT,
        codigo_operacion TEXT,
        sincronizado INTEGER DEFAULT 1,
        creado_en TEXT
      )
    ''');
  }

  Future<void> _crearTablaPendientes(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS compras_pendientes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        viaje_id INTEGER,
        ruta TEXT,
        reserva_ids_json TEXT,
        asiento_ids_json TEXT,
        asientos_texto TEXT,
        pasajero TEXT,
        dni TEXT,
        email TEXT,
        telefono TEXT,
        metodo TEXT,
        monto REAL,
        estado TEXT DEFAULT 'pendiente',
        error TEXT,
        creado_en TEXT,
        sincronizado_en TEXT
      )
    ''');
  }

  Future<void> _safeAlter(Database db, String sql) async {
    try {
      await db.execute(sql);
    } catch (_) {
      // Si la columna ya existe, ignoramos el error.
    }
  }

  // =========================
  // HISTORIAL LOCAL
  // =========================

  Future<int> insertarHistorial(Map<String, dynamic> row) async {
    final db = await database;

    final data = {
      ...row,
      'sincronizado': row['sincronizado'] ?? 1,
      'creado_en': row['creado_en'] ?? DateTime.now().toIso8601String(),
    };

    return await db.insert(tableHistorial, data);
  }

  Future<List<Map<String, dynamic>>> listarHistorial() async {
    final db = await database;
    return await db.query(tableHistorial, orderBy: 'id DESC');
  }

  Future<int> eliminarHistorial(int id) async {
    final db = await database;
    return await db.delete(
      tableHistorial,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> limpiarHistorial() async {
    final db = await database;
    await db.delete(tableHistorial);
  }

  // =========================
  // COMPRAS PENDIENTES OFFLINE
  // =========================

  Future<int> insertarCompraPendiente(Map<String, dynamic> row) async {
    final db = await database;

    final data = {
      ...row,
      'estado': row['estado'] ?? 'pendiente',
      'creado_en': row['creado_en'] ?? DateTime.now().toIso8601String(),
    };

    return await db.insert(tablePendientes, data);
  }

  Future<List<Map<String, dynamic>>> listarComprasPendientes() async {
    final db = await database;

    return await db.query(
      tablePendientes,
      where: 'estado = ?',
      whereArgs: ['pendiente'],
      orderBy: 'id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> listarTodasComprasPendientes() async {
    final db = await database;

    return await db.query(
      tablePendientes,
      orderBy: 'id DESC',
    );
  }

  Future<int> marcarCompraSincronizada({
    required int id,
    String? codigoOperacion,
  }) async {
    final db = await database;

    return await db.update(
      tablePendientes,
      {
        'estado': 'sincronizado',
        'error': null,
        'sincronizado_en': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> marcarCompraConError({
    required int id,
    required String error,
  }) async {
    final db = await database;

    return await db.update(
      tablePendientes,
      {
        'estado': 'error',
        'error': error,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> eliminarCompraPendiente(int id) async {
    final db = await database;

    return await db.delete(
      tablePendientes,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> limpiarComprasPendientes() async {
    final db = await database;
    await db.delete(tablePendientes);
  }
}