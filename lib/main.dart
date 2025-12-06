import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/ui/login_page.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/ui/book_page.dart';

const supabaseUrl = 'https://hojcqndjpolqktiffgmj.supabase.co';
const supabaseKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhvamNxbmRqcG9scWt0aWZmZ21qIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ5OTA3MjksImV4cCI6MjA4MDU2NjcyOX0.SVuwx3OnDI3R7xNYgFMqA1cNmbdxrQ865UkefEzZi8Q';

Future<void> main() async {
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Widget page = const CircularProgressIndicator();

  @override
  void initState() {
    super.initState();
    isLogin();
  }

  void isLogin() {
    final user = Supabase.instance.client.auth.currentUser;

    setState(() {
      if (user != null) {
        page = const BookPage();
      } else {
        page = const LoginPage();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Responsi 2 Mobile Paket 3 H1D023095',
      debugShowCheckedModeBanner: false,
      home: page,
      theme: ThemeData(
        primarySwatch: Colors.brown,
        appBarTheme: const AppBarTheme(backgroundColor: Colors.brown),
        floatingActionButtonTheme:
            const FloatingActionButtonThemeData(backgroundColor: Colors.brown),
      ),
    );
  }
}
