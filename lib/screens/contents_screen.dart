import 'package:flutter/material.dart';
import '../models/letter.dart';
import 'about_screen.dart';
import 'letter_page_screen.dart';

class ContentsScreen extends StatelessWidget {
  final List<Letter> letters;

  const ContentsScreen({super.key, required this.letters});

  List<Letter> get _vowels => letters.where((l) => l.isVowel).toList();
  List<Letter> get _consonants => letters.where((l) => !l.isVowel).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const SizedBox.shrink(),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.orange),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Logo header
            const SizedBox(height: 8),
            Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Colors.orange, Colors.pink],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('ক', style: TextStyle(fontSize: 56, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 8),
                const Text('হাতের লেখা', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 24),

            _SectionGrid(title: 'স্বরবর্ণ', letters: _vowels, allLetters: letters, isVowel: true),
            const SizedBox(height: 24),
            _SectionGrid(title: 'ব্যঞ্জনবর্ণ', letters: _consonants, allLetters: letters, isVowel: false),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _SectionGrid extends StatelessWidget {
  final String title;
  final List<Letter> letters;
  final List<Letter> allLetters;
  final bool isVowel;

  const _SectionGrid({
    required this.title,
    required this.letters,
    required this.allLetters,
    required this.isVowel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1,
          ),
          itemCount: letters.length,
          itemBuilder: (context, i) {
            final letter = letters[i];
            final globalIndex = allLetters.indexWhere((l) => l.id == letter.id);
            return GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LetterPageScreen(letters: allLetters, startIndex: globalIndex),
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: isVowel ? Colors.orange.withValues(alpha: 0.15) : Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    letter.char,
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
