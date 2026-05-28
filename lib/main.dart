import 'package:flutter/material.dart';
import 'package:note_app/auth_screen.dart';
import 'package:note_app/notes_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://uhuukhotfcdkbbdmhogc.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVodXVraG90ZmNka2JiZG1ob2djIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkyNjk5MzEsImV4cCI6MjA5NDg0NTkzMX0.PHEUer4zcBu9iz6M7JFKbJJlGOwgy5DCuHAD8UHrCjA',
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notes App',
      theme: ThemeData(
        primarySwatch: Colors.amber,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
          brightness: Brightness.light,
        ),
      ),
      home: supabase.auth.currentUser == null
          // ? const NotesScreen()
          // : const AuthScreen(),
           ? const AuthScreen()
          : const NotesScreen(),
    );
  }
}
