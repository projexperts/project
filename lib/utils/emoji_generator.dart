import 'dart:math';

class EmojiGenerator {
  static final List<String> _emojis = [
    "😎", "🐼", "🦁", "🐶", "🐱", "🐯", "🐻",
    "🐸", "🐵", "🐨", "🐺", "🦊", "🐰",
    "🐴", "🐢", "🐙", "🦄", "🐲", "🐧",
    "🔥", "⭐", "⚡", "🌈", "🌟", "🎉"
  ];

  static String random() {
    final random = Random();
    return _emojis[random.nextInt(_emojis.length)];
  }
}
