import 'package:kasirku51/models/product_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._init();
  static DatabaseHelper get instance => _instance;
  static Database? _database;

  DatabaseHelper._init();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('flutter_kasirku.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
  product_id TEXT NOT NULL,
  image TEXT NOT NULL,
  name TEXT NOT NULL,
  price REAL NOT NULL,
  unit TEXT NOT NULL,
  discount REAL NOT NULL DEFAULT 0,
  description TEXT NOT NULL DEFAULT '',
  stock REAL NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        trx_id TEXT NOT NULL,
        created_at TEXT NOT NULL,
        total_amount REAL NOT NULL,
        pay_amount REAL NOT NULL,
        change_amount REAL NOT NULL
      )
    ''');
  }

  Future<int> createProduct(ProductModel product) async {
    final db = await database;

    return await db.insert('products', product.toMap());
  }

  Future<List<ProductModel>> readProducts({required String search, required int page, required int limit}) async {
    final db = await database;

    final List<Map<String, dynamic>> items = await db.query('products', orderBy: 'id DESC');

    return List.generate(items.length, ((index) => ProductModel.fromMap(items[index])));
  }

  Future<int> updateProduct(ProductModel product) async {
    final db = await database;

    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;

    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> countProducts({required String query}) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM products WHERE name LIKE ? OR product_id LIKE ?',
      ['%$query%', '%$query%'],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }
   Future<int> insertProduct(ProductModel product) async {
  final db = await database;
  final map = product.toMap();
  if (product.id == 0) map.remove('id'); // biar SQLite membuat id otomatis
  return db.insert('products', map);
}

  Future<List<ProductModel>> getProducts() async {
    final db = await database;
    final rows = await db.query('products', orderBy: 'name ASC');
    return rows.map((row) => ProductModel.fromMap(row)).toList();
  }
}