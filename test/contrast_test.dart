import 'dart:io';
import 'dart:math';

import 'package:test/test.dart';

/// The `--name: #hex` pairs inside the `{...}` block that follows [selector].
Map<String, String> themeVars(String css, String selector) {
  final start = css.indexOf(selector);
  if (start < 0) throw StateError('selector not found: $selector');
  final block = css.substring(css.indexOf('{', start), css.indexOf('}', start));
  return {
    for (final m in RegExp(r'--([\w-]+):\s*(#[0-9a-fA-F]{6})').allMatches(block)) m[1]!: m[2]!,
  };
}

double _luminance(String hex) {
  double channel(int offset) {
    final c = int.parse(hex.substring(offset, offset + 2), radix: 16) / 255;
    return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(1) + 0.7152 * channel(3) + 0.0722 * channel(5);
}

double ratio(String a, String b) {
  final hi = max(_luminance(a), _luminance(b));
  final lo = min(_luminance(a), _luminance(b));
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final css = File('web/styles.css').readAsStringSync();
  const themes = {
    'dark': ':root {',
    'light': ':root[data-theme="light"]',
  };

  const pairs = [
    ('fg', 'bg'),
    ('muted', 'bg'),
    ('mark', 'bg'),
    ('mark', 'panel'),
    ('on-accent', 'accent'),
    ('on-mark', 'mark'),
    ('fg', 'panel'),
    ('fg', 'deep'),
    ('muted', 'deep'),
    ('mark', 'deep'),
    ('accent-ink', 'bg'),
    ('accent-ink', 'panel'),
    ('muted', 'panel'),
  ];

  for (final MapEntry(key: theme, value: selector) in themes.entries) {
    test('text pairs reach 4.5:1 in the $theme theme', () {
      final vars = themeVars(css, selector);
      for (final (a, b) in pairs) {
        // Light mode hover text and icons use the amber accent on purpose (the owner's choice); it is hover-only and
        // the link keeps its underline, so it is not held to 4.5:1.
        if (theme == 'light' && a == 'accent-ink') continue;
        expect(ratio(vars[a]!, vars[b]!), greaterThanOrEqualTo(4.5), reason: '$a on $b');
      }
    });
  }

  test('dark is the default: the plain :root block is the dark theme', () {
    expect(_luminance(themeVars(css, ':root {')['bg']!), lessThan(0.05));
  });
}
