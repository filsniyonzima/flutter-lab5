import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'screens/posts_list_screen.dart';
import 'database/database_helper.dart';

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database before running app
  // This ensures database is ready when app starts
  try {
    final dbHelper = DatabaseHelper();
    await dbHelper.database; // This triggers database initialization
    print('Database initialized successfully');
  } catch (e) {
    print('Error initializing database: $e');
  }
  
  runApp(const OfflinePostsManagerApp());
}

class OfflinePostsManagerApp extends StatelessWidget {
  const OfflinePostsManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline Posts Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const PostsListScreen(),
    );
  }
}