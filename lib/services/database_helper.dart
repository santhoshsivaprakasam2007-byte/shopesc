import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// Stores the local image path of each product in SQLite
class DatabaseHelper {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await openDatabase(
      join(await getDatabasesPath(), 'shop.db'),
      version: 1,
      onCreate: (db, version) => db.execute(
        'CREATE TABLE product_images (productId TEXT PRIMARY KEY, imagePath TEXT)',
      ),
    );
    return _db!;
  }

  static Future<void> saveImagePath(String productId, String path) async {
    final database = await db;
    await database.insert(
      'product_images',
      {'productId': productId, 'imagePath': path},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<String?> getImagePath(String productId) async {
    final database = await db;
    final rows = await database.query('product_images',
        where: 'productId = ?', whereArgs: [productId]);
    return rows.isEmpty ? null : rows.first['imagePath'] as String;
  }
}
