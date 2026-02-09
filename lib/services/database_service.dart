import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/viviente.dart';

class DatabaseService {
  static const String _databaseName = 'ejec.db';
  static const int _databaseVersion = 10;
  static const String _tableName = 'vivientes';
  static const String _tableServidores = 'servidores';

  static DatabaseService? _instance;
  static Database? _database;

  DatabaseService._();

  static DatabaseService get instance {
    _instance ??= DatabaseService._();
    return _instance!;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        codigo_viviente TEXT NOT NULL,
        apellidos TEXT NOT NULL,
        nombres TEXT NOT NULL,
        dni TEXT,
        apellidos_nombres TEXT, -- Deprecated but kept for safety
        edad INTEGER NOT NULL,
        sexo TEXT NOT NULL,
        fecha_nacimiento TEXT NOT NULL,
        lugar_nacimiento TEXT NOT NULL,
        vive_papa TEXT NOT NULL,
        vive_mama TEXT NOT NULL,
        vive_otros TEXT NOT NULL,
        profesion TEXT,
        ocupacion TEXT NOT NULL,
        direccion TEXT NOT NULL,
        urbanizacion TEXT,
        distrito TEXT NOT NULL,
        departamento TEXT NOT NULL,
        telefono_fijo TEXT,
        celular TEXT,
        email TEXT,
        fecha_conversion TEXT,
        fecha_bautismo TEXT,
        estado_espiritual TEXT,
        asiste_iacym_pc TEXT,
        iglesia_asiste TEXT,
        fecha_ejec TEXT,
        lugar_ejec TEXT,
        invitado_por TEXT,
        enfermedad_medicacion TEXT,
        zona_pucallpa TEXT,
        observaciones TEXT,
        dispositivo_id TEXT NOT NULL,
        lote_envio TEXT,
        fecha_registro TEXT NOT NULL,
        estado TEXT NOT NULL DEFAULT 'PENDIENTE_ENVIO',
        apoderado_nombre TEXT,
        apoderado_celular TEXT,
        apoderado_parentesco TEXT,
        UNIQUE(apellidos, nombres, fecha_nacimiento)
      )
    ''');

    await db.execute('''
      CREATE TABLE $_tableServidores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        dni TEXT NOT NULL,
        nombres TEXT NOT NULL,
        apellidos TEXT NOT NULL,
        fecha_nacimiento TEXT NOT NULL,
        edad INTEGER NOT NULL,
        fecha_ejec_vivio TEXT NOT NULL,
        ministerio TEXT NOT NULL,
        direccion TEXT NOT NULL,
        email TEXT NOT NULL,
        celular TEXT NOT NULL,
        fecha_registro TEXT NOT NULL,
        estado TEXT NOT NULL DEFAULT 'PENDIENTE_ENVIO',
        lote_envio TEXT,
        asiste_iacym_pc TEXT,
        iglesia_asiste TEXT,
        UNIQUE(dni)
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_estado ON $_tableName(estado)
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add observaciones column
      await db.execute('ALTER TABLE $_tableName ADD COLUMN observaciones TEXT');
    }
    if (oldVersion < 3) {
      // Add split name columns
      await db.execute(
        'ALTER TABLE $_tableName ADD COLUMN apellidos TEXT DEFAULT ""',
      );
      await db.execute(
        'ALTER TABLE $_tableName ADD COLUMN nombres TEXT DEFAULT ""',
      );

      // Migrate data: copy old apellidos_nombres to apellidos as temporary fallback
      await db.execute(
        'UPDATE $_tableName SET apellidos = apellidos_nombres WHERE apellidos_nombres IS NOT NULL',
      );
    }
    if (oldVersion < 4) {
      // Add guardian contact columns
      await db.execute(
        'ALTER TABLE $_tableName ADD COLUMN apoderado_nombre TEXT',
      );
      await db.execute(
        'ALTER TABLE $_tableName ADD COLUMN apoderado_celular TEXT',
      );
      await db.execute(
        'ALTER TABLE $_tableName ADD COLUMN apoderado_parentesco TEXT',
      );
    }
    if (oldVersion < 5) {
      // Add dni column
      await db.execute('ALTER TABLE $_tableName ADD COLUMN dni TEXT');
    }
    if (oldVersion < 6) {
      // Add servidores table
      await db.execute('''
        CREATE TABLE $_tableServidores (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          dni TEXT NOT NULL,
          nombres TEXT NOT NULL,
          apellidos TEXT NOT NULL,
          fecha_nacimiento TEXT NOT NULL,
          edad INTEGER NOT NULL,
          fecha_ejec_vivio TEXT NOT NULL,
          ministerio TEXT NOT NULL,
          comision TEXT NOT NULL,
          celular TEXT NOT NULL,
          fecha_registro TEXT NOT NULL,
          estado TEXT NOT NULL DEFAULT 'PENDIENTE_ENVIO'
        )
      ''');
    }
    if (oldVersion < 7) {
      // Add direccion and email to servidores
      await db.execute(
        'ALTER TABLE $_tableServidores ADD COLUMN direccion TEXT NOT NULL DEFAULT ""',
      );
      await db.execute(
        'ALTER TABLE $_tableServidores ADD COLUMN email TEXT NOT NULL DEFAULT ""',
      );
    }
    if (oldVersion < 8) {
      // Migrate servidores table to remove comision
      // 1. Rename old table
      await db.execute(
        'ALTER TABLE $_tableServidores RENAME TO ${_tableServidores}_old',
      );

      // 2. Create new table without comision
      await db.execute('''
        CREATE TABLE $_tableServidores (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          dni TEXT NOT NULL,
          nombres TEXT NOT NULL,
          apellidos TEXT NOT NULL,
          fecha_nacimiento TEXT NOT NULL,
          edad INTEGER NOT NULL,
          fecha_ejec_vivio TEXT NOT NULL,
          ministerio TEXT NOT NULL,
          direccion TEXT NOT NULL,
          email TEXT NOT NULL,
          celular TEXT NOT NULL,
          fecha_registro TEXT NOT NULL,
          estado TEXT NOT NULL DEFAULT 'PENDIENTE_ENVIO'
        )
      ''');

      // 3. Copy data
      // Check if columns exist in old table to be safe
      await db.execute('''
        INSERT INTO $_tableServidores (
          id, dni, nombres, apellidos, fecha_nacimiento, edad, 
          fecha_ejec_vivio, ministerio, direccion, email, celular, fecha_registro, estado
        )
        SELECT 
          id, dni, nombres, apellidos, fecha_nacimiento, edad, 
          fecha_ejec_vivio, ministerio, 
          COALESCE(direccion, ''), -- Fallback if null
          COALESCE(email, ''),      -- Fallback if null
          celular, fecha_registro, estado
        FROM ${_tableServidores}_old
      ''');

      // 4. Drop old table
      await db.execute('DROP TABLE ${_tableServidores}_old');
    }
    if (oldVersion < 9) {
      // Add asiste_iacym_pc and iglesia_asiste to servidores
      await db.execute(
        'ALTER TABLE $_tableServidores ADD COLUMN asiste_iacym_pc TEXT',
      );
      await db.execute(
        'ALTER TABLE $_tableServidores ADD COLUMN iglesia_asiste TEXT',
      );
    }
    if (oldVersion < 10) {
      // Add lote_envio to servidores
      await db.execute(
        'ALTER TABLE $_tableServidores ADD COLUMN lote_envio TEXT',
      );
    }
  }

  Future<int> insertViviente(Viviente viviente) async {
    final db = await database;
    return await db.insert(_tableName, viviente.toMap());
  }

  Future<int> updateViviente(Viviente viviente) async {
    final db = await database;
    return await db.update(
      _tableName,
      viviente.toMap(),
      where: 'id = ?',
      whereArgs: [viviente.id],
    );
  }

  Future<int> deleteViviente(int id) async {
    final db = await database;
    return await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<Viviente?> getViviente(int id) async {
    final db = await database;
    final maps = await db.query(_tableName, where: 'id = ?', whereArgs: [id]);

    if (maps.isEmpty) return null;
    return Viviente.fromMap(maps.first);
  }

  Future<List<Viviente>> getAllVivientes() async {
    final db = await database;
    final maps = await db.query(_tableName, orderBy: 'id DESC');
    return maps.map((map) => Viviente.fromMap(map)).toList();
  }

  Future<List<Viviente>> getVivientesByEstado(String estado) async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      where: 'estado = ?',
      whereArgs: [estado],
      orderBy: 'id DESC',
    );
    return maps.map((map) => Viviente.fromMap(map)).toList();
  }

  /// PENDIENTE_ENVIO
  Future<List<Viviente>> getPendingVivientes() async {
    return await getVivientesByEstado('PENDIENTE_ENVIO');
  }

  Future<bool> checkDuplicate(
    String apellidos,
    String nombres,
    String fechaNacimiento,
  ) async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      where: 'apellidos = ? AND nombres = ? AND fecha_nacimiento = ?',
      whereArgs: [apellidos, nombres, fechaNacimiento],
    );
    return maps.isNotEmpty;
  }

  Future<int> markAsSent(List<int> ids, String loteEnvio) async {
    final db = await database;
    int count = 0;

    for (int id in ids) {
      count += await db.update(
        _tableName,
        {'estado': 'ENVIADO', 'lote_envio': loteEnvio},
        where: 'id = ?',
        whereArgs: [id],
      );
    }

    return count;
  }

  Future<int> getCountByEstado(String estado) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $_tableName WHERE estado = ?',
      [estado],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<Viviente>> searchVivientes(String query) async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      where: 'apellidos LIKE ? OR nombres LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'fecha_registro DESC',
    );
    return maps.map((map) => Viviente.fromMap(map)).toList();
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  // --- Servidores Methods ---

  Future<int> insertServidor(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert(_tableServidores, row);
  }

  Future<int> updateServidor(Map<String, dynamic> row) async {
    final db = await database;
    return await db.update(
      _tableServidores,
      row,
      where: 'id = ?',
      whereArgs: [row['id']],
    );
  }

  Future<int> deleteServidor(int id) async {
    final db = await database;
    return await db.delete(_tableServidores, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getAllServidores() async {
    final db = await database;
    return await db.query(_tableServidores, orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> getPendingServidores() async {
    final db = await database;
    return await db.query(
      _tableServidores,
      where: 'estado = ?',
      whereArgs: ['PENDIENTE_ENVIO'],
      orderBy: 'fecha_registro DESC',
    );
  }

  Future<int> markServidoresAsSent(List<int> ids, String loteEnvio) async {
    final db = await database;
    int count = 0;
    for (int id in ids) {
      count += await db.update(
        _tableServidores,
        {'estado': 'ENVIADO', 'lote_envio': loteEnvio},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
    return count;
  }
}
