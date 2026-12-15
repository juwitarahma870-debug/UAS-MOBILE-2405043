import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/gear_item.dart';
import '../models/user_account.dart';

class LocalDatabaseService {
  static final LocalDatabaseService instance = LocalDatabaseService._internal();
  static Database? _database;

  LocalDatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath = await getDatabasesPath();
    final String path = join(dbPath, 'lensvault.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        nim TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE gear_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        price INTEGER NOT NULL,
        description TEXT NOT NULL,
        image_path TEXT
      )
    ''');

    await db.insert('users', {
      'full_name': 'Mahasiswa Rokania',
      'nim': '2405000',
      'email': 'mahasiswa@rokania.ac.id',
      'password': 'password123',
    });

    var initialItems = [
      {
        'name': 'Sony A7 III Body',
        'category': 'Kamera',
        'price': 21500000,
        'description':
            'Kamera mirrorless full-frame 24.2MP dengan stabilisasi 5-axis, dual slot SD card, dan perekaman 4K HDR untuk kebutuhan foto maupun video.',
        'image_path': null,
      },
      {
        'name': 'Sigma 24-70mm f/2.8 DG DN',
        'category': 'Lensa',
        'price': 14800000,
        'description':
            'Lensa zoom standar serbaguna dengan bukaan konstan f/2.8, autofokus cepat dan senyap, serta ketajaman tinggi di seluruh rentang fokal.',
        'image_path': null,
      },
      {
        'name': 'Godox SL60IIBi LED Light',
        'category': 'Lighting',
        'price': 2350000,
        'description':
            'Lampu studio LED bi-color 2800K-6500K dengan kontrol intensitas halus dan bowens mount untuk pencahayaan konten kreator dan wawancara.',
        'image_path': null,
      },
      {
        'name': 'Rode Wireless GO II',
        'category': 'Audio & Tripod',
        'price': 4200000,
        'description':
            'Sistem mikrofon nirkabel dual-channel dengan jangkauan stabil, perekaman internal onboard, dan kompatibilitas luas untuk kamera maupun ponsel.',
        'image_path': null,
      },
    ];

    for (final item in initialItems) {
      await db.insert('gear_items', item);
    }
  }

  Future<UserAccount?> registerUser(UserAccount user) async {
    final Database db = await database;
    var existing = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [user.email.trim().toLowerCase()],
    );
    if (existing.isNotEmpty) {
      return null;
    }

    final int id = await db.insert('users', {
      'full_name': user.fullName.trim(),
      'nim': user.nim.trim(),
      'email': user.email.trim().toLowerCase(),
      'password': user.password,
    });
    return user.copyWith(id: id, email: user.email.trim().toLowerCase());
  }

  Future<UserAccount?> loginUser(String email, String password) async {
    final Database db = await database;
    var rows = await db.query(
      'users',
      where: 'LOWER(email) = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), password],
    );
    if (rows.isEmpty) return null;
    return UserAccount.fromMap(rows.first);
  }

  Future<bool> updateUserProfile(UserAccount user) async {
    if (user.id == null) return false;
    final Database db = await database;
    var conflict = await db.query(
      'users',
      where: 'LOWER(email) = ? AND id != ?',
      whereArgs: [user.email.trim().toLowerCase(), user.id],
    );
    if (conflict.isNotEmpty) return false;

    final int count = await db.update(
      'users',
      {
        'full_name': user.fullName.trim(),
        'nim': user.nim.trim(),
        'email': user.email.trim().toLowerCase(),
      },
      where: 'id = ?',
      whereArgs: [user.id],
    );
    return count > 0;
  }

  Future<int> insertGearItem(GearItem item) async {
    final Database db = await database;
    return db.insert('gear_items', {
      'name': item.name.trim(),
      'category': item.category.trim(),
      'price': item.price,
      'description': item.description.trim(),
      'image_path': item.imagePath,
    });
  }

  Future<List<GearItem>> getAllGearItems() async {
    final Database db = await database;
    var rows = await db.query(
      'gear_items',
      orderBy: 'id DESC',
    );
    return rows.map((row) => GearItem.fromMap(row)).toList();
  }

  Future<int> updateGearItem(GearItem item) async {
    if (item.id == null) return 0;
    final Database db = await database;
    return db.update(
      'gear_items',
      {
        'name': item.name.trim(),
        'category': item.category.trim(),
        'price': item.price,
        'description': item.description.trim(),
        'image_path': item.imagePath,
      },
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteGearItem(int id) async {
    final Database db = await database;
    return db.delete(
      'gear_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}