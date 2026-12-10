import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:matrix/matrix.dart';

abstract class FontFallback {
  static String? _systemEmojiFont;

  /// On Linux, glyphs missing from the configured fonts are resolved by the
  /// engine itself, which often picks a monochrome font for emoji. Asks
  /// fontconfig for the color emoji font the system prefers, so it can be
  /// added to every fallback list.
  static Future<void> init() async {
    if (kIsWeb || !Platform.isLinux) return;
    try {
      final result = await Process.run('fc-match', [
        '--format',
        '%{family[0]}\n%{color}',
        'emoji',
      ]);
      final lines = (result.stdout as String).split('\n');
      if (result.exitCode == 0 &&
          lines.length == 2 &&
          lines.first.isNotEmpty &&
          lines.last == 'True') {
        _systemEmojiFont = lines.first;
      }
    } catch (e) {
      Logs().w('Unable to query the system emoji font', e);
    }
    _systemEmojiFont ??= 'Noto Color Emoji';
    Logs().i('System emoji font: $_systemEmojiFont');
  }

  /// Turns a comma separated fallback font setting into a fallback list,
  /// with Twemoji first if enabled and the system emoji font last.
  static List<String> of(String fonts, {bool twemoji = false}) => [
    if (twemoji) 'Twemoji Mozilla',
    ...fonts.split(',').where((font) => font.isNotEmpty),
    ?_systemEmojiFont,
  ];
}
