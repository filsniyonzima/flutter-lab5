import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/post.dart';

class DatabaseHelper {
  // Singleton pattern with factory
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  
  // Factory constructor - returns the same instance every time
  factory DatabaseHelper() {
    return _instance;
  }
  
  DatabaseHelper._internal();

  static Database? _database;

  // Get database instance (opens if not already open)
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialize database
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'offline_posts.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Create table when database is first created
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE posts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL
      )
    ''');
  }

  // CREATE: Add a new post
  Future<int> insertPost(Post post) async {
    Database db = await database;
    return await db.insert('posts', post.toMap());
  }

  // READ: Get all posts
  Future<List<Post>> getAllPosts() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'posts',
      orderBy: 'id DESC',
    );
    
    return List.generate(maps.length, (i) {
      return Post.fromMap(maps[i]);
    });
  }

  // READ: Get a single post by id
  Future<Post?> getPostById(int id) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'posts',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (maps.isNotEmpty) {
      return Post.fromMap(maps.first);
    }
    return null;
  }

  // UPDATE: Edit an existing post
  Future<int> updatePost(Post post) async {
    Database db = await database;
    return await db.update(
      'posts',
      post.toMap(),
      where: 'id = ?',
      whereArgs: [post.id],
    );
  }

  // DELETE: Remove a post
  Future<int> deletePost(int id) async {
    Database db = await database;
    return await db.delete(
      'posts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE: Delete all posts
  Future<int> deleteAllPosts() async {
    Database db = await database;
    return await db.delete('posts');
  }

  // COUNT: Get number of posts
  Future<int> getPostCount() async {
    Database db = await database;
    final List<Map<String, dynamic>> result = await db.rawQuery('SELECT COUNT(*) as count FROM posts');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}