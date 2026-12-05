import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../model/product_model.dart';

// CONTROLLER: all database + image saving logic lives here
class ProductController {
  static final ProductController instance = ProductController._();
  ProductController._();

  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'shop.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE products(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          price REAL,
          description TEXT,
          imagePath TEXT
        )
      '''),
    );
  }

  // Copy the picked image into the app's own folder and return the new path
  Future<String> saveImage(File picked) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}${extension(picked.path)}';
    final saved = await picked.copy(join(dir.path, fileName));
    return saved.path;
  }

  // CREATE
  Future<int> addProduct(ProductModel p) async {
    final db = await _database;
    return db.insert('products', p.toMap());
  }

  // READ
  Future<List<ProductModel>> getProducts() async {
    final db = await _database;
    final rows = await db.query('products', orderBy: 'id DESC');
    return rows.map((r) => ProductModel.fromMap(r)).toList();
  }

  // UPDATE
  Future<int> updateProduct(ProductModel p) async {
    final db = await _database;
    return db.update('products', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
  }

  // DELETE (also removes the image file)
  Future<void> deleteProduct(ProductModel p) async {
    final db = await _database;
    await db.delete('products', where: 'id = ?', whereArgs: [p.id]);
    final file = File(p.imagePath);
    if (await file.exists()) await file.delete();
  }
}
