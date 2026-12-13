import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/letter.dart';
import 'screens/contents_screen.dart';

void main() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  runApp(const KolomPakhiApp());
}

class KolomPakhiApp extends StatelessWidget {
  const KolomPakhiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'হাতের লেখা',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: const _LoadingScreen(),
    );
  }
}

class _LoadingScreen extends StatefulWidget {
  const _LoadingScreen();

  @override
  State<_LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<_LoadingScreen> {
  List<Letter>? _letters;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLetters();
  }

  Future<void> _loadLetters() async {
    try {
      final data = await rootBundle.loadString('assets/letters.json');
      final json = jsonDecode(data) as List<dynamic>;
      final letters = json.map((e) => Letter.fromJson(e as Map<String, dynamic>)).toList();
      setState(() => _letters = letters);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(body: Center(child: Text('Error: $_error')));
    }
    if (_letters == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.orange)));
    }
    return ContentsScreen(letters: _letters!);
  }
}
