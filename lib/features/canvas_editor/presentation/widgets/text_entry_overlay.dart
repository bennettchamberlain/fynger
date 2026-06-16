import 'package:flutter/material.dart';

/// Palette used by both the text editor and the pen tool.
const List<Color> kCanvasColors = [
  Colors.white,
  Colors.black,
  Color(0xFFD62976), // fynger pink
  Color(0xFFFF3B30),
  Color(0xFFFF9500),
  Color(0xFFFFCC00),
  Color(0xFF34C759),
  Color(0xFF00C7BE),
  Color(0xFF007AFF),
  Color(0xFF5856D6),
  Color(0xFFAF52DE),
  Color(0xFF8E8E93),
];

/// Selectable font families. `null` family means the app's default font.
const Map<String, String?> kFontChoices = {
  'Classic': null,
  'Serif': 'serif',
  'Mono': 'monospace',
};

/// Result of editing a text overlay.
class TextEntryResult {
  const TextEntryResult({
    required this.text,
    required this.color,
    required this.fontFamily,
    required this.hasBackground,
  });

  final String text;
  final Color color;
  final String? fontFamily;
  final bool hasBackground;
}

/// Full-screen text composer (Instagram-style): big centred input, a color
/// strip, font chips and a highlight toggle. Returns a [TextEntryResult] or
/// `null` if cancelled / left empty.
class TextEntryOverlay extends StatefulWidget {
  const TextEntryOverlay({
    super.key,
    this.initialText = '',
    this.initialColor = Colors.white,
    this.initialFontFamily,
    this.initialHasBackground = false,
  });

  final String initialText;
  final Color initialColor;
  final String? initialFontFamily;
  final bool initialHasBackground;

  @override
  State<TextEntryOverlay> createState() => _TextEntryOverlayState();
}

class _TextEntryOverlayState extends State<TextEntryOverlay> {
  late final TextEditingController _controller;
  late Color _color;
  late String? _fontFamily;
  late bool _hasBackground;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
    _color = widget.initialColor;
    _fontFamily = widget.initialFontFamily;
    _hasBackground = widget.initialHasBackground;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pop(
      TextEntryResult(
        text: text,
        color: _color,
        fontFamily: _fontFamily,
        hasBackground: _hasBackground,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      color: _hasBackground ? Colors.black : _color,
      fontFamily: _fontFamily,
      fontWeight: FontWeight.w700,
      fontSize: 30,
      backgroundColor: _hasBackground ? _color : null,
    );

    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.85),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Row(
            children: [
              IconButton(
                tooltip: 'Highlight',
                onPressed: () =>
                    setState(() => _hasBackground = !_hasBackground),
                icon: Icon(
                  _hasBackground
                      ? Icons.format_color_fill
                      : Icons.format_color_text,
                  color: Colors.white,
                ),
              ),
              TextButton(
                onPressed: _done,
                child: const Text(
                  'Done',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  textAlign: TextAlign.center,
                  maxLines: null,
                  cursorColor: _color,
                  style: textStyle,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Type something',
                    hintStyle: TextStyle(color: Colors.white54),
                  ),
                ),
              ),
            ),
          ),
          // Font chips.
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final entry in kFontChoices.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(
                        entry.key,
                        style: TextStyle(fontFamily: entry.value),
                      ),
                      selected: _fontFamily == entry.value,
                      onSelected: (_) =>
                          setState(() => _fontFamily = entry.value),
                    ),
                  ),
              ],
            ),
          ),
          // Color strip.
          SizedBox(
            height: 64,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              children: [
                for (final color in kCanvasColors)
                  GestureDetector(
                    onTap: () => setState(() => _color = color),
                    child: Container(
                      width: 36,
                      height: 36,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _color == color
                              ? const Color(0xFFD62976)
                              : Colors.white,
                          width: _color == color ? 3 : 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
