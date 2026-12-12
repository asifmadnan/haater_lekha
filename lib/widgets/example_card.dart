import 'package:flutter/material.dart';
import '../models/letter.dart';
import '../services/audio_service.dart';

class ExampleCard extends StatefulWidget {
  final Example example;
  final String highlight;

  const ExampleCard({super.key, required this.example, required this.highlight});

  @override
  State<ExampleCard> createState() => _ExampleCardState();
}

class _ExampleCardState extends State<ExampleCard> {
  bool _canPlay = false;

  @override
  void initState() {
    super.initState();
    AudioService.shared.canPlay(widget.example.audio).then((v) {
      if (mounted) setState(() => _canPlay = v);
    });
  }

  List<InlineSpan> _buildHighlightedSpans() {
    final word = widget.example.word;
    final highlight = widget.highlight;
    final spans = <InlineSpan>[];

    if (highlight.isEmpty) {
      spans.add(TextSpan(text: word));
      return spans;
    }

    int start = 0;
    // Find all occurrences of highlight in word
    while (start <= word.length) {
      final idx = word.indexOf(highlight, start);
      if (idx == -1) {
        spans.add(TextSpan(text: word.substring(start)));
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: word.substring(start, idx)));
      }
      // Expand to full grapheme cluster end by taking highlight + any following combining chars
      int end = idx + highlight.length;
      // Collect any trailing combining Unicode characters (category Mn/Mc/Me)
      while (end < word.length) {
        final cp = word.runes.elementAtOrNull(
            word.substring(0, end).runes.length);
        if (cp == null) break;
        final cat = _unicodeCategory(cp);
        if (cat == 'Mn' || cat == 'Mc' || cat == 'Me') {
          end += String.fromCharCode(cp).length;
        } else {
          break;
        }
      }
      spans.add(TextSpan(
        text: word.substring(idx, end),
        style: const TextStyle(
          color: Colors.red,
          fontWeight: FontWeight.bold,
        ),
      ));
      start = end;
    }
    return spans;
  }

  // Minimal Unicode category check for Bengali combining marks
  String _unicodeCategory(int codePoint) {
    // Bengali combining marks range: U+0981–U+0983, U+09BC, U+09BE–U+09CD, U+09D7
    if ((codePoint >= 0x0981 && codePoint <= 0x0983) ||
        codePoint == 0x09BC ||
        (codePoint >= 0x09BE && codePoint <= 0x09CD) ||
        codePoint == 0x09D7) {
      return 'Mn';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Image placeholder
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                widget.example.word,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500, color: Colors.black),
                children: _buildHighlightedSpans(),
              ),
            ),
          ),
          if (_canPlay)
            IconButton(
              icon: const Icon(Icons.volume_up, color: Colors.orange, size: 28),
              onPressed: () => AudioService.shared.play(widget.example.audio),
            ),
        ],
      ),
    );
  }
}
