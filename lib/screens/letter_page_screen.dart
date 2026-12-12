import 'package:flutter/material.dart';
import '../models/letter.dart';
import '../services/audio_service.dart';
import '../widgets/example_card.dart';
import '../widgets/trace_pad.dart';

class LetterPageScreen extends StatefulWidget {
  final List<Letter> letters;
  final int startIndex;

  const LetterPageScreen({super.key, required this.letters, required this.startIndex});

  @override
  State<LetterPageScreen> createState() => _LetterPageScreenState();
}

class _LetterPageScreenState extends State<LetterPageScreen> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.startIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.letters.length,
        itemBuilder: (context, index) {
          return _SingleLetterPage(letter: widget.letters[index]);
        },
      ),
    );
  }
}

class _SingleLetterPage extends StatefulWidget {
  final Letter letter;
  const _SingleLetterPage({required this.letter});

  @override
  State<_SingleLetterPage> createState() => _SingleLetterPageState();
}

class _SingleLetterPageState extends State<_SingleLetterPage> {
  bool _canPlay = false;

  @override
  void initState() {
    super.initState();
    AudioService.shared.canPlay(widget.letter.audio).then((v) {
      if (mounted) setState(() => _canPlay = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final letter = widget.letter;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back button + letter header
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      letter.char,
                      style: const TextStyle(fontSize: 100, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                if (_canPlay)
                  IconButton(
                    icon: const Icon(Icons.volume_up, color: Colors.orange, size: 32),
                    onPressed: () => AudioService.shared.play(letter.audio),
                  )
                else
                  const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 24),

            // Examples
            if (letter.examples.isNotEmpty) ...[
              const Text('Examples', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 12),
              ...letter.examples.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ExampleCard(example: e, highlight: letter.char),
              )),
              const SizedBox(height: 24),
            ],

            // Tracing practice
            const Text('Practice', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 12),
            TracePad(letter: letter.char),
          ],
        ),
      ),
    );
  }
}
