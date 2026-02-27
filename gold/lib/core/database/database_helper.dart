import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../features/home/models/product_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gold_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Migrate from version 1 to 2 - add categories table
    if (oldVersion < 2) {
      const idType = 'TEXT PRIMARY KEY';
      const textType = 'TEXT NOT NULL';
      const textTypeNullable = 'TEXT';

      await db.execute('''
        CREATE TABLE IF NOT EXISTS categories (
          id $idType,
          name $textType,
          description $textTypeNullable,
          image $textTypeNullable,
          createdAt $textType,
          updatedAt $textType
        )
      ''');
    }
    // Migrate from version 2 to 3 - add making charges percent fields
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE products ADD COLUMN makingCharges REAL');
      await db.execute('ALTER TABLE products ADD COLUMN makingChargesPercent REAL');
      await db.execute('ALTER TABLE categories ADD COLUMN makingChargesMin REAL');
      await db.execute('ALTER TABLE categories ADD COLUMN makingChargesMax REAL');
      await db.execute('ALTER TABLE categories ADD COLUMN makingChargesPercentDefault REAL');
      await db.execute('ALTER TABLE categories ADD COLUMN makingChargesPercentByMaterial TEXT');
    }
    // Migrate from version 3 to 4 - add variantType column
    if (oldVersion < 4) {
      try {
        await db.execute('ALTER TABLE products ADD COLUMN variantType TEXT');
      } on DatabaseException catch (e) {
        if (!e.toString().contains('duplicate column name')) {
          rethrow;
        }
      }
    }
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const textTypeNullable = 'TEXT';
    const integerType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';
    const realTypeNullable = 'REAL';

    // Products table
    await db.execute('''
      CREATE TABLE products (
        id $idType,
        name $textType,
        description $textType,
        price $realType,
        originalPrice $realTypeNullable,
        makingCharges $realType,
        makingChargesPercent $realTypeNullable,
        images $textType,
        category $textType,
        material $textTypeNullable,
        weight $realTypeNullable,
        sizes $textTypeNullable,
        variantType $textTypeNullable,
        stock $integerType,
        rating $realType,
        numReviews $integerType,
        isFeatured $integerType,
        isNewArrival $integerType,
        isBestSeller $integerType,
        tags $textTypeNullable,
        soldCount $integerType,
        viewCount $integerType,
        createdAt $textType,
        updatedAt $textType
      )
    ''');

    // Categories table
    await db.execute('''
      CREATE TABLE categories (
        id $idType,
        name $textType,
        description $textTypeNullable,
        image $textTypeNullable,
        makingChargesMin $realTypeNullable,
        makingChargesMax $realTypeNullable,
        makingChargesPercentDefault $realTypeNullable,
        makingChargesPercentByMaterial $textTypeNullable,
        createdAt $textType,
        updatedAt $textType
      )
    ''');

    // Cart table
    await db.execute('''
      CREATE TABLE cart (
        id $idType,
        productId $textType,
        quantity $integerType,
        size $textTypeNullable,
        addedAt $textType
      )
    ''');

    // Wishlist table
    await db.execute('''
      CREATE TABLE wishlist (
        id $idType,
        productId $textType,
        addedAt $textType
      )
    ''');

    // Create indexes for better query performance
    await db.execute('''
      CREATE INDEX idx_products_category ON products(category)
    ''');

    await db.execute('''
      CREATE INDEX idx_products_featured ON products(isFeatured)
    ''');

    await db.execute('''
      CREATE INDEX idx_products_new_arrival ON products(isNewArrival)
    ''');

    await db.execute('''
      CREATE INDEX idx_products_best_seller ON products(isBestSeller)
    ''');
  }

  // ============ CATEGORIES CRUD ============
  Future<void> insertCategories(List<Map<String, dynamic>> categories) async {
    final db = await database;
    final batch = db.batch();
    for (var category in categories) {
      batch.insert('categories', category, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getAllCategories() async {
    final db = await database;
    return await db.query('categories');
  }

  // ============ CART CRUD ============
  Future<void> insertCartItem(Map<String, dynamic> item) async {
    final db = await database;
    await db.insert('cart', item, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateCartItemQuantity(String id, int quantity) async {
    final db = await database;
    await db.update('cart', {'quantity': quantity}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> removeCartItem(String id) async {
    final db = await database;
    await db.delete('cart', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearCart() async {
    final db = await database;
    await db.delete('cart');
  }

  Future<List<Map<String, dynamic>>> getCartItems() async {
    final db = await database;
    return await db.query('cart');
  }

  // ============ WISHLIST CRUD ============
  Future<void> insertWishlistItem(Map<String, dynamic> item) async {
    final db = await database;
    await db.insert('wishlist', item, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeWishlistItem(String id) async {
    final db = await database;
    await db.delete('wishlist', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getWishlistItems() async {
    final db = await database;
    return await db.query('wishlist');
  }

  // ============ PRODUCTS CRUD ============

  /// Insert a product
  Future<void> insertProduct(ProductModel product) async {
    final db = await database;
    await db.insert(
      'products',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Insert multiple products
  Future<void> insertProducts(List<ProductModel> products) async {
    final db = await database;
    final batch = db.batch();

    for (var product in products) {
      batch.insert(
        'products',
        product.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Get all products
  Future<List<ProductModel>> getAllProducts({
    int? limit,
    int? offset,
    String? category,
    bool? isFeatured,
    bool? isNewArrival,
    bool? isBestSeller,
  }) async {
    final db = await database;

    // Build WHERE clause
    final List<String> whereConditions = [];
    final List<dynamic> whereArgs = [];

    if (category != null) {
      whereConditions.add('category = ?');
      whereArgs.add(category);
    }

    if (isFeatured != null) {
      whereConditions.add('isFeatured = ?');
      whereArgs.add(isFeatured ? 1 : 0);
    }

    if (isNewArrival != null) {
      whereConditions.add('isNewArrival = ?');
      whereArgs.add(isNewArrival ? 1 : 0);
    }

    if (isBestSeller != null) {
      whereConditions.add('isBestSeller = ?');
      whereArgs.add(isBestSeller ? 1 : 0);
    }

    final whereClause = whereConditions.isNotEmpty
        ? whereConditions.join(' AND ')
        : null;

    final maps = await db.query(
      'products',
      where: whereClause,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'createdAt DESC',
      limit: limit,
      offset: offset,
    );

    return maps.map((map) => ProductModel.fromMap(map)).toList();
  }

  /// Get product by ID
  Future<ProductModel?> getProductById(String id) async {
    final db = await database;

    final maps = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return ProductModel.fromMap(maps.first);
    }
    return null;
  }

  /// Get featured products
  Future<List<ProductModel>> getFeaturedProducts({int limit = 10}) async {
    return await getAllProducts(
      isFeatured: true,
      limit: limit,
    );
  }

  /// Get new arrival products
  Future<List<ProductModel>> getNewArrivals({int limit = 10}) async {
    return await getAllProducts(
      isNewArrival: true,
      limit: limit,
    );
  }

  /// Get best seller products
  Future<List<ProductModel>> getBestSellers({int limit = 10}) async {
    final db = await database;

    final maps = await db.query(
      'products',
      where: 'isBestSeller = ?',
      whereArgs: [1],
      orderBy: 'soldCount DESC',
      limit: limit,
    );

    return maps.map((map) => ProductModel.fromMap(map)).toList();
  }

  /// Get recommendations (high rating products)
  Future<List<ProductModel>> getRecommendations({int limit = 10}) async {
    final db = await database;

    final maps = await db.query(
      'products',
      where: 'stock > ?',
      whereArgs: [0],
      orderBy: 'rating DESC, soldCount DESC',
      limit: limit,
    );

    return maps.map((map) => ProductModel.fromMap(map)).toList();
  }

  /// Search products
  Future<List<ProductModel>> searchProducts(String query) async {
    final db = await database;

    final maps = await db.query(
      'products',
      where: 'name LIKE ? OR description LIKE ? OR tags LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'createdAt DESC',
    );

    return maps.map((map) => ProductModel.fromMap(map)).toList();
  }

  /// Get products by category
  Future<List<ProductModel>> getProductsByCategory(
    String category, {
    int? limit,
  }) async {
    return await getAllProducts(
      category: category,
      limit: limit,
    );
  }

  /// Update product
  Future<int> updateProduct(ProductModel product) async {
    final db = await database;

    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  /// Delete product
  Future<int> deleteProduct(String id) async {
    final db = await database;

    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete all products
  Future<int> deleteAllProducts() async {
    final db = await database;
    return await db.delete('products');
  }

  /// Get product count
  Future<int> getProductCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM products');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Check if products exist
  Future<bool> hasProducts() async {
    final count = await getProductCount();
    return count > 0;
  }

  /// Clear and refresh products (delete all and insert new)
  Future<void> refreshProducts(List<ProductModel> products) async {
    final db = await database;

    await db.transaction((txn) async {
      // Delete all existing products
      await txn.delete('products');

      // Insert new products
      final batch = txn.batch();
      for (var product in products) {
        batch.insert(
          'products',
          product.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  /// Delete the database (useful for development/testing)
  Future<void> deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'gold_app.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }

  /// Close the database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
