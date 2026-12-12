import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class TracePad extends StatefulWidget {
  final String letter;
  final void Function(bool)? onDrawingChanged;

  const TracePad({super.key, required this.letter, this.onDrawingChanged});

  @override
  State<TracePad> createState() => _TracePadState();
}

class _TracePadState extends State<TracePad> {
  final List<Offset?> _points = [];
  List<Offset> _dots = [];
  bool _dotsReady = false;

  static const double _padWidth = 300;
  static const double _padHeight = 260;

  @override
  void initState() {
    super.initState();
    _buildDots();
  }

  @override
  void didUpdateWidget(TracePad old) {
    super.didUpdateWidget(old);
    if (old.letter != widget.letter) {
      setState(() { _dots = []; _dotsReady = false; _points.clear(); });
      _buildDots();
    }
  }

  Future<void> _buildDots() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, _padWidth, _padHeight));

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _padWidth, _padHeight),
      Paint()..color = const Color(0xFF000000),
    );

    final tp = TextPainter(
      text: TextSpan(
        text: widget.letter,
        style: const TextStyle(
          fontSize: _padHeight * 0.72,
          color: Color(0xFFFFFFFF),
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: _padWidth);

    tp.paint(canvas, Offset((_padWidth - tp.width) / 2, (_padHeight - tp.height) / 2));

    final picture = recorder.endRecording();
    final image = await picture.toImage(_padWidth.toInt(), _padHeight.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();

    if (byteData == null || !mounted) return;

    final bytes = byteData.buffer.asUint8List();
    final w = _padWidth.toInt();
    final h = _padHeight.toInt();
    final dots = <Offset>[];

    const step = 8;
    for (int y = 0; y < h; y += step) {
      for (int x = 0; x < w; x += step) {
        final idx = (y * w + x) * 4;
        if (idx + 2 >= bytes.length) continue;
        final brightness = (bytes[idx] + bytes[idx + 1] + bytes[idx + 2]) / 3;
        if (brightness > 100) {
          dots.add(Offset(x.toDouble(), y.toDouble()));
        }
      }
    }

    setState(() { _dots = dots; _dotsReady = true; });
  }

  void _clear() => setState(() => _points.clear());

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: _padWidth,
          height: _padHeight,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) { widget.onDrawingChanged?.call(true); setState(() => _points.add(e.localPosition)); },
              onPointerMove: (e) => setState(() => _points.add(e.localPosition)),
              onPointerUp: (_) { widget.onDrawingChanged?.call(false); setState(() => _points.add(null)); },
              onPointerCancel: (_) { widget.onDrawingChanged?.call(false); setState(() => _points.add(null)); },
              child: CustomPaint(
                size: const Size(_padWidth, _padHeight),
                painter: _CombinedPainter(
                  dots: _dotsReady ? _dots : const [],
                  points: _points,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _clear,
          icon: const Icon(Icons.refresh, color: Colors.orange),
          label: const Text('Clear', style: TextStyle(color: Colors.orange)),
        ),
      ],
    );
  }
}

class _CombinedPainter extends CustomPainter {
  final List<Offset> dots;
  final List<Offset?> points;

  _CombinedPainter({required this.dots, required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw dots
    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;
    for (final dot in dots) {
      canvas.drawCircle(dot, 2.0, dotPaint);
    }

    // Draw user trace
    final tracePaint = Paint()
      ..color = Colors.orange
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, tracePaint);
      }
    }
  }

  @override
  bool shouldRepaint(_CombinedPainter old) => true;
}
