import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class DatabaseHelper {
  // Singleton pattern
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'doganlar_studio.db');

    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Müşderiler (Customers) tablitsasy
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Duşuşyklar (Appointments) tablitsasy
    await db.execute('''
      CREATE TABLE appointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        service_type TEXT NOT NULL,
        status TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (customer_id) REFERENCES customers (id) ON DELETE CASCADE
      )
    ''');

    // Galereýa (Gallery) tablitsasy
    await db.execute('''
      CREATE TABLE gallery (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        image_path TEXT NOT NULL,
        category TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Hyzmatlar (Services) tablitsasy
    await db.execute('''
      CREATE TABLE services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    // Rol (Role) tablitsasy
    await db.execute('''
      CREATE TABLE role (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    // Ulanyjylar (Users) tablitsasy
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        token TEXT NOT NULL UNIQUE,
        role INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        salary REAL DEFAULT 0,
        FOREIGN KEY (role) REFERENCES role (id)
      )
    ''');

    // Enjamlar (Equipments) tablitsasy
    await db.execute('''
      CREATE TABLE equipments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        count INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Sargyt görnüşleri (Order Types) tablitsasy
    await db.execute('''
      CREATE TABLE order_types (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    print('Maglumatlaryň binýady döredildi: doganlar_studio.db');

    // Başlangyç maglumatlary goşmak (Seed data)
    // Admin rol döretmek
    int adminRoleId = await db.insert('role', {'name': 'Admin'});

    // Admin ulanyjy döretmek
    await db.insert('users', {
      'name': 'Administrator',
      'token': 'admin_token_12345',
      'role': adminRoleId,
      'is_active': 1,
      'salary': 0,
    });

    print('Admin rol we ulanyjy döredildi');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Users tablisasyna täze sütünleri goşmak
      try {
        await db.execute(
          'ALTER TABLE users ADD COLUMN is_active INTEGER NOT NULL DEFAULT 1',
        );
        await db.execute('ALTER TABLE users ADD COLUMN salary REAL DEFAULT 0');
      } catch (e) {
        print('Users sütüni goşulanda ýalňyşlyk (ähtimal eýýäm bar): $e');
      }

      // Enjamlar (Equipments) tablitsasyny döretmek
      await db.execute('''
        CREATE TABLE IF NOT EXISTS equipments (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          count INTEGER NOT NULL DEFAULT 0
        )
      ''');

      // Sargyt görnüşleri (Order Types) tablitsasyny döretmek
      await db.execute('''
        CREATE TABLE IF NOT EXISTS order_types (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE
        )
      ''');

      print('Maglumatlar binýady wersiýa 2-ä täzelendi');
    }

    if (oldVersion < 3) {
      // Services tablisasyny ýönekeýleşdirmek (Diňe Name)
      try {
        await db.execute('ALTER TABLE services RENAME TO services_old');
        await db.execute('''
          CREATE TABLE services (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL
          )
        ''');
        await db.execute('''
          INSERT INTO services (id, name)
          SELECT id, name FROM services_old
        ''');
        await db.execute('DROP TABLE services_old');
        print('Services tablitsasy wersiýa 3-e täzelendi (Diňe Name)');
      } catch (e) {
        print('Services migration error: $e');
      }
    }
  }

  // CRUD operasiýalary - Müşderiler

  Future<int> insertCustomer(Map<String, dynamic> customer) async {
    Database db = await database;
    return await db.insert('customers', customer);
  }

  Future<List<Map<String, dynamic>>> getAllCustomers() async {
    Database db = await database;
    return await db.query('customers', orderBy: 'created_at DESC');
  }

  Future<Map<String, dynamic>?> getCustomer(int id) async {
    Database db = await database;
    List<Map<String, dynamic>> results = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> updateCustomer(int id, Map<String, dynamic> customer) async {
    Database db = await database;
    return await db.update(
      'customers',
      customer,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteCustomer(int id) async {
    Database db = await database;
    return await db.delete('customers', where: 'id = ?', whereArgs: [id]);
  }

  // CRUD operasiýalary - Duşuşyklar

  Future<int> insertAppointment(Map<String, dynamic> appointment) async {
    Database db = await database;
    return await db.insert('appointments', appointment);
  }

  Future<List<Map<String, dynamic>>> getAllAppointments() async {
    Database db = await database;
    return await db.rawQuery('''
      SELECT a.*, c.name as customer_name, c.phone as customer_phone
      FROM appointments a
      LEFT JOIN customers c ON a.customer_id = c.id
      ORDER BY a.date DESC, a.time DESC
    ''');
  }

  Future<List<Map<String, dynamic>>> getAppointmentsByDate(String date) async {
    Database db = await database;
    return await db.rawQuery(
      '''
      SELECT a.*, c.name as customer_name, c.phone as customer_phone
      FROM appointments a
      LEFT JOIN customers c ON a.customer_id = c.id
      WHERE a.date = ?
      ORDER BY a.time ASC
    ''',
      [date],
    );
  }

  Future<int> updateAppointment(
    int id,
    Map<String, dynamic> appointment,
  ) async {
    Database db = await database;
    return await db.update(
      'appointments',
      appointment,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAppointment(int id) async {
    Database db = await database;
    return await db.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }

  // CRUD operasiýalary - Galereýa

  Future<int> insertGalleryItem(Map<String, dynamic> item) async {
    Database db = await database;
    return await db.insert('gallery', item);
  }

  Future<List<Map<String, dynamic>>> getAllGalleryItems() async {
    Database db = await database;
    return await db.query('gallery', orderBy: 'created_at DESC');
  }

  Future<List<Map<String, dynamic>>> getGalleryByCategory(
    String category,
  ) async {
    Database db = await database;
    return await db.query(
      'gallery',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'created_at DESC',
    );
  }

  Future<int> deleteGalleryItem(int id) async {
    Database db = await database;
    return await db.delete('gallery', where: 'id = ?', whereArgs: [id]);
  }

  // CRUD operasiýalary - Hyzmatlar

  Future<int> insertService(Map<String, dynamic> service) async {
    Database db = await database;
    return await db.insert('services', service);
  }

  Future<List<Map<String, dynamic>>> getAllServices() async {
    Database db = await database;
    return await db.query('services');
  }

  Future<int> updateService(int id, Map<String, dynamic> service) async {
    Database db = await database;
    return await db.update(
      'services',
      service,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteService(int id) async {
    Database db = await database;
    return await db.delete('services', where: 'id = ?', whereArgs: [id]);
  }

  // CRUD operasiýalary - Role (Rol)

  Future<int> insertRole(Map<String, dynamic> role) async {
    Database db = await database;
    return await db.insert('role', role);
  }

  Future<List<Map<String, dynamic>>> getAllRoles() async {
    Database db = await database;
    return await db.query('role');
  }

  Future<Map<String, dynamic>?> getRole(int id) async {
    Database db = await database;
    List<Map<String, dynamic>> results = await db.query(
      'role',
      where: 'id = ?',
      whereArgs: [id],
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> updateRole(int id, Map<String, dynamic> role) async {
    Database db = await database;
    return await db.update('role', role, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteRole(int id) async {
    Database db = await database;
    return await db.delete('role', where: 'id = ?', whereArgs: [id]);
  }

  // CRUD operasiýalary - Users (Ulanyjylar)

  Future<int> insertUser(Map<String, dynamic> user) async {
    Database db = await database;
    return await db.insert('users', user);
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    Database db = await database;
    return await db.rawQuery('''
      SELECT u.*, r.name as role_name
      FROM users u
      LEFT JOIN role r ON u.role = r.id
    ''');
  }

  Future<Map<String, dynamic>?> getUser(int id) async {
    Database db = await database;
    List<Map<String, dynamic>> results = await db.rawQuery(
      '''
      SELECT u.*, r.name as role_name
      FROM users u
      LEFT JOIN role r ON u.role = r.id
      WHERE u.id = ?
    ''',
      [id],
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<Map<String, dynamic>?> getUserByToken(String token) async {
    Database db = await database;
    List<Map<String, dynamic>> results = await db.rawQuery(
      '''
      SELECT u.*, r.name as role_name
      FROM users u
      LEFT JOIN role r ON u.role = r.id
      WHERE u.token = ?
    ''',
      [token],
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> updateUser(int id, Map<String, dynamic> user) async {
    Database db = await database;
    return await db.update('users', user, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteUser(int id) async {
    Database db = await database;
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // CRUD operasiýalary - Enjamlar (Equipments)

  Future<int> insertEquipment(Map<String, dynamic> equipment) async {
    Database db = await database;
    return await db.insert('equipments', equipment);
  }

  Future<List<Map<String, dynamic>>> getAllEquipments() async {
    Database db = await database;
    return await db.query('equipments');
  }

  Future<int> updateEquipment(int id, Map<String, dynamic> equipment) async {
    Database db = await database;
    return await db.update(
      'equipments',
      equipment,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteEquipment(int id) async {
    Database db = await database;
    return await db.delete('equipments', where: 'id = ?', whereArgs: [id]);
  }

  // CRUD operasiýalary - Sargyt görnüşleri (Order Types)

  Future<int> insertOrderType(Map<String, dynamic> orderType) async {
    Database db = await database;
    return await db.insert('order_types', orderType);
  }

  Future<List<Map<String, dynamic>>> getAllOrderTypes() async {
    Database db = await database;
    return await db.query('order_types');
  }

  Future<int> updateOrderType(int id, Map<String, dynamic> orderType) async {
    Database db = await database;
    return await db.update(
      'order_types',
      orderType,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteOrderType(int id) async {
    Database db = await database;
    return await db.delete('order_types', where: 'id = ?', whereArgs: [id]);
  }

  // Binýady ýapmak
  Future<void> close() async {
    Database db = await database;
    db.close();
  }
}
