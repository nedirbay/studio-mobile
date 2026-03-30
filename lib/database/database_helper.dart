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
      version: 11,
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

    // Çykdajylar (Expenses) tablitsasy
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        description TEXT,
        created_at TEXT NOT NULL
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

    // Sargytlar (Orders) tablisalaryny döretmek
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_name TEXT NOT NULL,
        customer_phone TEXT NOT NULL,
        total_amount REAL DEFAULT 0,
        paid_amount REAL DEFAULT 0,
        remaining_amount REAL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE order_days (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        address TEXT NOT NULL,
        daily_price REAL DEFAULT 0,
        time TEXT,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE order_day_equipments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_day_id INTEGER NOT NULL,
        equipment_id INTEGER NOT NULL,
        count INTEGER NOT NULL,
        FOREIGN KEY (order_day_id) REFERENCES order_days (id) ON DELETE CASCADE,
        FOREIGN KEY (equipment_id) REFERENCES equipments (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE order_day_services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_day_id INTEGER NOT NULL,
        service_id INTEGER NOT NULL,
        count INTEGER NOT NULL,
        FOREIGN KEY (order_day_id) REFERENCES order_days (id) ON DELETE CASCADE,
        FOREIGN KEY (service_id) REFERENCES services (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE order_staff (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE order_staff_equipment (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_staff_id INTEGER NOT NULL,
        equipment_id INTEGER NOT NULL,
        count INTEGER NOT NULL,
        FOREIGN KEY (order_staff_id) REFERENCES order_staff (id) ON DELETE CASCADE,
        FOREIGN KEY (equipment_id) REFERENCES equipments (id)
      )
    ''');

    print('Sargytlar tablisalary döredildi');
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

    if (oldVersion < 4) {
      // Sargytlar (Orders) tablisalaryny döretmek
      await db.execute('''
        CREATE TABLE orders (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          customer_name TEXT NOT NULL,
          customer_phone TEXT NOT NULL,
          total_amount REAL DEFAULT 0,
          paid_amount REAL DEFAULT 0,
          remaining_amount REAL DEFAULT 0,
          created_at TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE order_days (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          order_id INTEGER NOT NULL,
          date TEXT NOT NULL,
          address TEXT NOT NULL,
          daily_price REAL DEFAULT 0,
          FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE TABLE order_day_equipments (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          order_day_id INTEGER NOT NULL,
          equipment_id INTEGER NOT NULL,
          count INTEGER NOT NULL,
          FOREIGN KEY (order_day_id) REFERENCES order_days (id) ON DELETE CASCADE,
          FOREIGN KEY (equipment_id) REFERENCES equipments (id)
        )
      ''');

      await db.execute('''
        CREATE TABLE order_day_services (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          order_day_id INTEGER NOT NULL,
          service_id INTEGER NOT NULL,
          count INTEGER NOT NULL,
          FOREIGN KEY (order_day_id) REFERENCES order_days (id) ON DELETE CASCADE,
          FOREIGN KEY (service_id) REFERENCES services (id)
        )
      ''');

      await db.execute('''
        CREATE TABLE order_staff (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          order_id INTEGER NOT NULL,
          user_id INTEGER NOT NULL,
          FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
          FOREIGN KEY (user_id) REFERENCES users (id)
        )
      ''');

      await db.execute('''
        CREATE TABLE order_staff_equipment (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          order_staff_id INTEGER NOT NULL,
          equipment_id INTEGER NOT NULL,
          count INTEGER NOT NULL,
          FOREIGN KEY (order_staff_id) REFERENCES order_staff (id) ON DELETE CASCADE,
          FOREIGN KEY (equipment_id) REFERENCES equipments (id)
        )
      ''');

      print(
        'Maglumatlar binýady wersiýa 4-ä täzelendi (Sargytlar tablisalary goşuldy)',
      );
    }

    if (oldVersion < 6) {
      // Sargytlar (Orders) tablisalaryny ätiýaçlyk üçin döretmek (eger ýok bolsa)
      await db.execute('''
        CREATE TABLE IF NOT EXISTS orders (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          customer_name TEXT NOT NULL,
          customer_phone TEXT NOT NULL,
          total_amount REAL DEFAULT 0,
          paid_amount REAL DEFAULT 0,
          remaining_amount REAL DEFAULT 0,
          created_at TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS order_days (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          order_id INTEGER NOT NULL,
          date TEXT NOT NULL,
          address TEXT NOT NULL,
          daily_price REAL DEFAULT 0,
          time TEXT,
          FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS order_day_equipments (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          order_day_id INTEGER NOT NULL,
          equipment_id INTEGER NOT NULL,
          count INTEGER NOT NULL,
          FOREIGN KEY (order_day_id) REFERENCES order_days (id) ON DELETE CASCADE,
          FOREIGN KEY (equipment_id) REFERENCES equipments (id)
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS order_day_services (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          order_day_id INTEGER NOT NULL,
          service_id INTEGER NOT NULL,
          count INTEGER NOT NULL,
          FOREIGN KEY (order_day_id) REFERENCES order_days (id) ON DELETE CASCADE,
          FOREIGN KEY (service_id) REFERENCES services (id)
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS order_staff (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          order_id INTEGER NOT NULL,
          user_id INTEGER NOT NULL,
          FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
          FOREIGN KEY (user_id) REFERENCES users (id)
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS order_staff_equipment (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          order_staff_id INTEGER NOT NULL,
          equipment_id INTEGER NOT NULL,
          count INTEGER NOT NULL,
          FOREIGN KEY (order_staff_id) REFERENCES order_staff (id) ON DELETE CASCADE,
          FOREIGN KEY (equipment_id) REFERENCES equipments (id)
        )
      ''');
      print('Sargytlar tablisalary barlanyldy we döredildi (wersiýa 6)');
    }

    if (oldVersion < 7) {
      // Çykdajylar (Expenses) tablitsasyny döretmek
      await db.execute('''
        CREATE TABLE IF NOT EXISTS expenses (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          amount REAL NOT NULL,
          date TEXT NOT NULL,
          description TEXT,
          created_at TEXT NOT NULL
        )
      ''');
      print('Çykdajylar (Expenses) tablitsasy döredildi (wersiýa 7)');
    }

    if (oldVersion < 8) {
      // Çykdajylar tablitsasynyň strukturasyny üýtgetmek (title aýyrmak)
      await db.execute('ALTER TABLE expenses RENAME TO expenses_old');

      await db.execute('''
        CREATE TABLE expenses (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          amount REAL NOT NULL,
          date TEXT NOT NULL,
          description TEXT,
          created_at TEXT NOT NULL
        )
      ''');

      // Köne maglumatlary täze tablitsa geçirmek
      await db.execute('''
        INSERT INTO expenses (id, amount, date, description, created_at)
        SELECT id, amount, date, description, created_at FROM expenses_old
      ''');

      await db.execute('DROP TABLE expenses_old');

      print('Çykdajylar tablitsasy täzelendi (Ady aýyryldy, wersiýa 8)');
    }
    if (oldVersion < 9) {
      // Sargytlar (Orders) tablitsasyna sargyt görnüşini (order_type_id) goşmak
      try {
        await db.execute(
          'ALTER TABLE orders ADD COLUMN order_type_id INTEGER REFERENCES order_types(id)',
        );
        print('Orders tablitsasyna order_type_id sütüni goşuldy (wersiýa 9)');
      } catch (e) {
        print('Orders sütüni goşulanda ýalňyşlyk (ähtimal eýýäm bar): $e');
      }
    }

    if (oldVersion < 10) {
      // Users tablitsasyna telefon we avatar goşmak
      try {
        await db.execute('ALTER TABLE users ADD COLUMN phone TEXT');
        await db.execute('ALTER TABLE users ADD COLUMN avatar_path TEXT');
        print(
          'Users tablitsasyna phone we avatar_path sütünleri goşuldy (wersiýa 10)',
        );
      } catch (e) {
        print('Users sütüni goşulanda ýalňyşlyk: $e');
      }
    }

    if (oldVersion < 11) {
      await _upgradeToVersion11(db);
      print(
        'Database upgraded to version 11 (Staff Attendance & Equipment Status)',
      );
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

  // CRUD operasiýalary - Sargytlar (Orders)

  Future<int> insertOrder(Map<String, dynamic> order) async {
    Database db = await database;
    return await db.insert('orders', order);
  }

  Future<int> insertOrderDay(Map<String, dynamic> day) async {
    Database db = await database;
    return await db.insert('order_days', day);
  }

  Future<int> insertOrderDayEquipment(Map<String, dynamic> item) async {
    Database db = await database;
    return await db.insert('order_day_equipments', item);
  }

  Future<int> insertOrderDayService(Map<String, dynamic> item) async {
    Database db = await database;
    return await db.insert('order_day_services', item);
  }

  Future<int> insertOrderStaff(Map<String, dynamic> staff) async {
    Database db = await database;
    return await db.insert('order_staff', staff);
  }

  Future<int> insertOrderStaffEquipment(Map<String, dynamic> item) async {
    Database db = await database;
    return await db.insert('order_staff_equipment', item);
  }

  Future<List<Map<String, dynamic>>> getAllOrders() async {
    Database db = await database;
    return await db.rawQuery('''
      SELECT o.*, ot.name as order_type_name
      FROM orders o
      LEFT JOIN order_types ot ON o.order_type_id = ot.id
      ORDER BY o.created_at DESC
    ''');
  }

  // Version 11 Migration and New Methods

  Future<void> _upgradeToVersion11(Database db) async {
    // Staff Attendance table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS staff_attendance (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        arrived_at TEXT,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Add columns to order_staff_equipment for tracking status
    try {
      await db.execute(
        'ALTER TABLE order_staff_equipment ADD COLUMN received_at TEXT',
      );
      await db.execute(
        'ALTER TABLE order_staff_equipment ADD COLUMN returned_at TEXT',
      );
    } catch (e) {
      print('Version 11 migration error (columns might exist): $e');
    }
  }

  // CRUD for Staff Attendance
  Future<int> insertAttendance(Map<String, dynamic> attendance) async {
    Database db = await database;
    return await db.insert('staff_attendance', attendance);
  }

  Future<Map<String, dynamic>?> getAttendance(
    int orderId,
    int userId,
    String date,
  ) async {
    Database db = await database;
    List<Map<String, dynamic>> results = await db.query(
      'staff_attendance',
      where: 'order_id = ? AND user_id = ? AND date = ?',
      whereArgs: [orderId, userId, date],
    );
    return results.isNotEmpty ? results.first : null;
  }

  // Methods for Worker Dashboard

  // Get orders assigned to a specific staff member
  Future<List<Map<String, dynamic>>> getOrdersForStaff(int userId) async {
    Database db = await database;
    return await db.rawQuery(
      '''
      SELECT o.*, ot.name as order_type_name, od.date as order_date, od.address, od.time
      FROM orders o
      JOIN order_staff os ON o.id = os.order_id
      LEFT JOIN order_days od ON o.id = od.order_id
      LEFT JOIN order_types ot ON o.order_type_id = ot.id
      WHERE os.user_id = ?
      ORDER BY od.date DESC, od.time ASC
    ''',
      [userId],
    );
  }

  // Get today's orders for a specific staff member
  Future<List<Map<String, dynamic>>> getTodayOrdersForStaff(
    int userId,
    String date,
  ) async {
    Database db = await database;
    return await db.rawQuery(
      '''
      SELECT o.*, ot.name as order_type_name, od.date as order_date, od.address, od.time, od.id as order_day_id
      FROM orders o
      JOIN order_staff os ON o.id = os.order_id
      JOIN order_days od ON o.id = od.order_id
      LEFT JOIN order_types ot ON o.order_type_id = ot.id
      WHERE os.user_id = ? AND od.date = ?
      ORDER BY od.time ASC
    ''',
      [userId, date],
    );
  }

  // Get equipment assigned to a specific staff member
  Future<List<Map<String, dynamic>>> getEquipmentForStaff(int userId) async {
    Database db = await database;
    return await db.rawQuery(
      '''
      SELECT ose.*, e.name as equipment_name, o.customer_name, od.date as order_date, od.address
      FROM order_staff_equipment ose
      JOIN order_staff os ON ose.order_staff_id = os.id
      JOIN equipments e ON ose.equipment_id = e.id
      JOIN orders o ON os.order_id = o.id
      LEFT JOIN order_days od ON o.id = od.order_id 
      WHERE os.user_id = ?
      ORDER BY od.date DESC
    ''',
      [userId],
    );
  }

  // Update equipment status (receive/return)
  Future<int> updateStaffEquipmentStatus(
    int id, {
    String? receivedAt,
    String? returnedAt,
  }) async {
    Database db = await database;
    Map<String, dynamic> updates = {};
    if (receivedAt != null) updates['received_at'] = receivedAt;
    if (returnedAt != null) updates['returned_at'] = returnedAt;

    if (updates.isEmpty) return 0;

    return await db.update(
      'order_staff_equipment',
      updates,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, dynamic>?> getOrderWithDetails(int orderId) async {
    Database db = await database;

    // Order info
    List<Map<String, dynamic>> orders = await db.rawQuery(
      '''
      SELECT o.*, ot.name as order_type_name
      FROM orders o
      LEFT JOIN order_types ot ON o.order_type_id = ot.id
      WHERE o.id = ?
    ''',
      [orderId],
    );
    if (orders.isEmpty) return null;

    Map<String, dynamic> order = Map<String, dynamic>.from(orders.first);

    // Order Days
    List<Map<String, dynamic>> days = await db.query(
      'order_days',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );

    List<Map<String, dynamic>> daysWithDetails = [];
    for (var day in days) {
      Map<String, dynamic> dayMap = Map<String, dynamic>.from(day);

      // Equipments for this day
      dayMap['equipments'] = await db.rawQuery(
        '''
        SELECT ode.*, e.name as equipment_name
        FROM order_day_equipments ode
        JOIN equipments e ON ode.equipment_id = e.id
        WHERE ode.order_day_id = ?
      ''',
        [day['id']],
      );

      // Services for this day
      dayMap['services'] = await db.rawQuery(
        '''
        SELECT ods.*, s.name as service_name
        FROM order_day_services ods
        JOIN services s ON ods.service_id = s.id
        WHERE ods.order_day_id = ?
      ''',
        [day['id']],
      );

      daysWithDetails.add(dayMap);
    }
    order['days'] = daysWithDetails;

    // Staff and their equipment
    List<Map<String, dynamic>> staffList = await db.rawQuery(
      '''
      SELECT os.*, u.name as staff_name
      FROM order_staff os
      JOIN users u ON os.user_id = u.id
      WHERE os.order_id = ?
    ''',
      [orderId],
    );

    List<Map<String, dynamic>> staffWithEquip = [];
    for (var staff in staffList) {
      Map<String, dynamic> staffMap = Map<String, dynamic>.from(staff);
      staffMap['equipments'] = await db.rawQuery(
        '''
        SELECT ose.*, e.name as equipment_name
        FROM order_staff_equipment ose
        JOIN equipments e ON ose.equipment_id = e.id
        WHERE ose.order_staff_id = ?
      ''',
        [staff['id']],
      );
      staffWithEquip.add(staffMap);
    }
    order['staff'] = staffWithEquip;

    return order;
  }

  Future<List<Map<String, dynamic>>> getOrdersForDate(String date) async {
    Database db = await database;

    // Get orders that have a schedule for this date
    final List<Map<String, dynamic>> orders = await db.rawQuery(
      '''
      SELECT o.*, od.address as day_address, od.daily_price as day_price, od.time as day_time
      FROM orders o
      JOIN order_days od ON o.id = od.order_id
      WHERE od.date = ?
    ''',
      [date],
    );

    if (orders.isEmpty) return [];

    List<Map<String, dynamic>> results = [];

    for (var orderRow in orders) {
      final order = Map<String, dynamic>.from(orderRow);
      final int orderId = order['id'];

      // Get assigned staff for this order
      final List<Map<String, dynamic>> staff = await db.rawQuery(
        '''
        SELECT u.name
        FROM order_staff os
        JOIN users u ON os.user_id = u.id
        WHERE os.order_id = ?
      ''',
        [orderId],
      );

      order['staff_names'] = staff.map((s) => s['name'] as String).toList();
      results.add(order);
    }

    return results;
  }

  Future<int> updateOrder(int id, Map<String, dynamic> order) async {
    Database db = await database;
    return await db.update('orders', order, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteOrderDays(int orderId) async {
    Database db = await database;
    return await db.delete(
      'order_days',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
  }

  Future<int> deleteOrderStaff(int orderId) async {
    Database db = await database;
    return await db.delete(
      'order_staff',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
  }

  Future<int> deleteOrder(int id) async {
    Database db = await database;
    // ON DELETE CASCADE will handle related tables
    return await db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearTable(String table) async {
    final db = await database;
    await db.delete(table);
  }

  Future<void> deleteNotIn(String table, List<int> ids) async {
    if (ids.isEmpty) return;
    final db = await database;
    final placeholders = List.filled(ids.length, '?').join(',');
    await db.delete(table, where: 'id NOT IN ($placeholders)', whereArgs: ids);
  }

  Future<int> insertOrReplace(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(
      table,
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Binýady ýapmak
  Future<void> close() async {
    Database db = await database;
    db.close();
  }

  Future<List<Map<String, dynamic>>> getAssignedEquipments() async {
    Database db = await database;
    return await db.rawQuery('''
      SELECT 
        u.name as staff_name,
        e.name as equipment_name,
        ose.count as count,
        o.customer_name as order_name,
        o.id as order_id,
        o.created_at as order_date
      FROM order_staff_equipment ose
      JOIN order_staff os ON ose.order_staff_id = os.id
      JOIN users u ON os.user_id = u.id
      JOIN equipments e ON ose.equipment_id = e.id
      JOIN orders o ON os.order_id = o.id
      ORDER BY u.name, o.created_at DESC
    ''');
  }

  Future<Map<String, dynamic>> getFinancialStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    Database db = await database;
    String whereClause = '';
    List<dynamic> args = [];

    if (startDate != null && endDate != null) {
      whereClause = 'WHERE created_at BETWEEN ? AND ?';
      // Format dates as ISO8601 strings to match SQLite storage
      args = [startDate.toIso8601String(), endDate.toIso8601String()];
    }

    final orderStats = await db.rawQuery('''
      SELECT 
        COUNT(*) as count,
        SUM(total_amount) as total_amount,
        SUM(paid_amount) as paid_amount,
        SUM(remaining_amount) as remaining_amount
      FROM orders
      $whereClause
    ''', args);

    final expenseStats = await db.rawQuery('''
      SELECT SUM(amount) as total_expenses
      FROM expenses
      $whereClause
    ''', args);

    double totalExpenses = 0.0;
    if (expenseStats.isNotEmpty &&
        expenseStats.first['total_expenses'] != null) {
      totalExpenses = (expenseStats.first['total_expenses'] as num).toDouble();
    }

    if (orderStats.isNotEmpty) {
      final stats = Map<String, dynamic>.from(orderStats.first);
      stats['total_expenses'] = totalExpenses;
      return stats;
    } else {
      return {
        'count': 0,
        'total_amount': 0.0,
        'paid_amount': 0.0,
        'remaining_amount': 0.0,
        'total_expenses': totalExpenses,
      };
    }
  }

  // CRUD operasiýalary - Çykdajylar (Expenses)

  Future<int> insertExpense(Map<String, dynamic> expense) async {
    Database db = await database;
    return await db.insert('expenses', expense);
  }

  Future<List<Map<String, dynamic>>> getAllExpenses() async {
    Database db = await database;
    return await db.query('expenses', orderBy: 'date DESC, created_at DESC');
  }

  Future<int> updateExpense(int id, Map<String, dynamic> expense) async {
    Database db = await database;
    return await db.update(
      'expenses',
      expense,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteExpense(int id) async {
    Database db = await database;
    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }
}
