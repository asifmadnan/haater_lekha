import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'models/letter.dart';
import 'screens/contents_screen.dart';
import 'services/version_check_service.dart';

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
    _init();
  }

  Future<void> _init() async {
    final results = await Future.wait([
      _fetchLetters(),
      checkVersion(),
    ]);

    final letters = results[0] as List<Letter>?;
    final versionResult = results[1] as VersionCheckResult;

    if (!mounted) return;

    if (letters == null) return; // error already set

    setState(() => _letters = letters);

    if (versionResult.status == VersionStatus.blocked) {
      _showBlockedDialog(versionResult);
    } else if (versionResult.status == VersionStatus.warn) {
      _showWarnDialog(versionResult);
    }
  }

  Future<List<Letter>?> _fetchLetters() async {
    try {
      final data = await rootBundle.loadString('assets/letters.json');
      final json = jsonDecode(data) as List<dynamic>;
      return json.map((e) => Letter.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
      return null;
    }
  }

  void _showBlockedDialog(VersionCheckResult result) {
    final storeUrl = Platform.isIOS ? result.storeIos : result.storeAndroid;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text('Update Required'),
          content: Text(
            result.message ?? 'This version is no longer supported. Please update to continue.',
          ),
          actions: [
            if (storeUrl != null)
              TextButton(
                onPressed: () => launchUrl(Uri.parse(storeUrl), mode: LaunchMode.externalApplication),
                child: const Text('Update Now'),
              ),
          ],
        ),
      ),
    );
  }

  void _showWarnDialog(VersionCheckResult result) {
    final storeUrl = Platform.isIOS ? result.storeIos : result.storeAndroid;
    String content = result.message ?? 'A newer version is available. This version will be retired soon.';
    if (result.blockDate != null) {
      final d = result.blockDate!;
      content += '\n\nRetires: ${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} UTC';
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Version Notice'),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Dismiss'),
          ),
          if (storeUrl != null)
            TextButton(
              onPressed: () => launchUrl(Uri.parse(storeUrl), mode: LaunchMode.externalApplication),
              child: const Text('Update'),
            ),
        ],
      ),
    );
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
