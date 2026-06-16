import 'package:flutter/material.dart';

/// Bundled PNG stickers shipped in `images/stickers/`. Drop new PNGs in that
/// folder and add their paths here to grow the pack.
const List<String> kAssetStickers = [
  'images/stickers/heart.png',
  'images/stickers/star.png',
  'images/stickers/dot.png',
];

const List<String> _emojis = [
  '😀', '😂', '🥹', '😍', '😎', '🤩', '🥳', '😭',
  '😡', '🤯', '🥶', '🤔', '🙃', '😏', '😴', '🤤',
  '❤️', '🔥', '✨', '🎉', '💯', '👀', '👍', '🙌',
  '🙏', '💪', '🤝', '👑', '🌈', '☀️', '🌙', '⭐',
  '🍕', '🍔', '🍟', '☕', '🍺', '🎶', '⚽', '🏆',
  '📍', '💸', '🚀', '💀', '🐶', '🐱', '🦄', '🌸',
];

/// Bottom sheet that lets the user pick an emoji glyph or a bundled PNG
/// sticker. Calls [onEmoji] / [onAsset] and closes itself.
class StickerPickerSheet extends StatelessWidget {
  const StickerPickerSheet({
    super.key,
    required this.onEmoji,
    required this.onAsset,
  });

  final ValueChanged<String> onEmoji;
  final ValueChanged<String> onAsset;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: SafeArea(
        child: SizedBox(
          height: 380,
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const TabBar(
                labelColor: Color(0xFFD62976),
                indicatorColor: Color(0xFFD62976),
                tabs: [
                  Tab(text: 'Emoji'),
                  Tab(text: 'Stickers'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    GridView.count(
                      crossAxisCount: 6,
                      padding: const EdgeInsets.all(12),
                      children: [
                        for (final emoji in _emojis)
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).pop();
                              onEmoji(emoji);
                            },
                            child: Center(
                              child: Text(
                                emoji,
                                style: const TextStyle(fontSize: 30),
                              ),
                            ),
                          ),
                      ],
                    ),
                    GridView.count(
                      crossAxisCount: 4,
                      padding: const EdgeInsets.all(12),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      children: [
                        for (final path in kAssetStickers)
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).pop();
                              onAsset(path);
                            },
                            child: Image.asset(path, fit: BoxFit.contain),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
