/// Pronunciation dictionary providing override mappings for TTS engines.
/// This prevents robotic or incorrect phonetic pronunciation.
class PronunciationDictionary {
  static const Map<String, String> _phonicsOverrides = {
    'A': 'ay',
    'a': 'aaa',
    'B': 'buh',
    'b': 'buh',
    'C': 'kuh',
    'c': 'kuh',
    'D': 'duh',
    'd': 'duh',
    'E': 'eh',
    'e': 'eh',
    'F': 'fff',
    'f': 'fff',
    'G': 'guh',
    'g': 'guh',
    'H': 'huh',
    'h': 'huh',
    'I': 'ih',
    'i': 'ih',
    'J': 'juh',
    'j': 'juh',
    'K': 'kuh',
    'k': 'kuh',
    'L': 'lll',
    'l': 'lll',
    'M': 'mmm',
    'm': 'mmm',
    'N': 'nnn',
    'n': 'nnn',
    'O': 'ah',
    'o': 'ah',
    'P': 'puh',
    'p': 'puh',
    'Q': 'kwuh',
    'q': 'kwuh',
    'R': 'rrr',
    'r': 'rrr',
    'S': 'sss',
    's': 'sss',
    'T': 'tuh',
    't': 'tuh',
    'U': 'uh',
    'u': 'uh',
    'V': 'vvv',
    'v': 'vvv',
    'W': 'wuh',
    'w': 'wuh',
    'X': 'ks',
    'x': 'ks',
    'Y': 'yuh',
    'y': 'yuh',
    'Z': 'zzz',
    'z': 'zzz',
  };

  static const Map<String, String> _wordOverrides = {
    'Xylophone': 'Zye-lo-phone',
    'xylophone': 'zye-lo-phone',
    'Jellyfish': 'Jell-ee-fish',
    'Yak': 'Yahk',
    'yak': 'yahk',
    'Uranus': 'Yoohr-uh-nuhs',
    'uranus': 'yoohr-uh-nuhs',
  };

  /// Get the kid-friendly phonetic sound of a letter
  static String getPhonicSound(String letter) {
    return _phonicsOverrides[letter] ?? letter;
  }

  /// Override specific word pronunciations for clear kid-safe narration
  static String normalizeForSpeech(String text) {
    String output = text;
    _wordOverrides.forEach((key, value) {
      output = output.replaceAll(RegExp(r'\b' + RegExp.escape(key) + r'\b'), value);
    });
    return output;
  }
}
