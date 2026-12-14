import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/letter.dart';
import '../services/audio_service.dart';

class ExampleCarousel extends StatefulWidget {
  final List<Example> examples;
  final String highlight;

  const ExampleCarousel({super.key, required this.examples, required this.highlight});

  @override
  State<ExampleCarousel> createState() => _ExampleCarouselState();
}

class _ExampleCarouselState extends State<ExampleCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.85);
  int _current = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 240,
          child: PageView.builder(
            controller: _controller,
            padEnds: false,
            itemCount: widget.examples.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: _ExampleSlide(
                example: widget.examples[i],
                highlight: widget.highlight,
              ),
            ),
          ),
        ),
        if (widget.examples.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.examples.length, (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == _current ? 20 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == _current ? Colors.orange : Colors.grey.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(4),
              ),
            )),
          ),
        ],
      ],
    );
  }
}

class _ExampleSlide extends StatefulWidget {
  final Example example;
  final String highlight;

  const _ExampleSlide({required this.example, required this.highlight});

  @override
  State<_ExampleSlide> createState() => _ExampleSlideState();
}

class _ExampleSlideState extends State<_ExampleSlide> {
  bool _canPlay = false;
  bool _hasImage = false;

  @override
  void initState() {
    super.initState();
    AudioService.shared.canPlay(widget.example.audio).then((v) {
      if (mounted) setState(() => _canPlay = v);
    });
    if (widget.example.image.isNotEmpty) {
      rootBundle.load('assets/images/${widget.example.image}').then((_) {
        if (mounted) setState(() => _hasImage = true);
      }).catchError((_) {});
    }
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
    while (start <= word.length) {
      final idx = word.indexOf(highlight, start);
      if (idx == -1) {
        spans.add(TextSpan(text: word.substring(start)));
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: word.substring(start, idx)));
      }
      int end = idx + highlight.length;
      while (end < word.length) {
        final cp = word.runes.elementAtOrNull(word.substring(0, end).runes.length);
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
        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
      ));
      start = end;
    }
    return spans;
  }

  String _unicodeCategory(int codePoint) {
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
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Image area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: _hasImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/${widget.example.image}',
                        fit: BoxFit.contain,
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Icon(Icons.image_outlined, size: 48, color: Colors.orange),
                      ),
                    ),
            ),
          ),

          // Word + audio
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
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
          ),
        ],
      ),
    );
  }
}
