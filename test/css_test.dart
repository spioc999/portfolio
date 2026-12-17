import 'dart:io';

import 'package:test/test.dart';

void main() {
  final css = File('web/styles.css').readAsStringSync();

  test('printing shows sections that were waiting to be revealed', () {
    expect(css, matches(RegExp(r'@media print[^\n]*\.pre\s*\{[^}]*opacity:\s*1')));
  });

  // A stray brace makes the browser silently drop the rule after it.
  test('braces are balanced', () {
    var depth = 0;
    for (final brace in RegExp('[{}]').allMatches(css)) {
      depth += brace[0] == '{' ? 1 : -1;
      expect(depth, isNonNegative, reason: 'extra } at offset ${brace.start}');
    }
    expect(depth, 0);
  });

  test('the photo strip is gone', () {
    expect(css, isNot(contains('.strip')));
  });

  test('hobby scene animations only exist where motion is allowed', () {
    final outside = css.replaceAll(RegExp(r'@media \(prefers-reduced-motion: no-preference\) \{\n(?:  [^\n]*\n)*\}'), '');
    expect(outside, isNot(matches(RegExp(r'\.(ball|arm|jumper|road|leg|bob|carry|nod|wave|dl-[a-z]+)[\w.-]*\s*\{[^}]*animation:'))));
  });

  // Touch browsers keep :hover on the last tapped element until a tap elsewhere.
  test('hover styles only exist where the pointer can hover', () {
    final outside = css
        .replaceAll(RegExp(r'@media \(hover: hover\)[^\n]*\{[^\n]*\}\s*$', multiLine: true), '')
        .replaceAll(RegExp(r'@media \(hover: hover\)[^\n]*\{\n(?:  [^\n]*\n)*\}'), '')
        .replaceAll(':not(:hover)', '');
    expect(RegExp(r'[^\n]*:hover[^\n{]*\{').allMatches(outside).map((m) => m[0]).toList(), isEmpty);
  });

  test('the theme switch stays out of sight until the script marks it ready', () {
    expect(css, matches(RegExp(r'\.switch\[data-pending\]\s*\{[^}]*visibility:\s*hidden')));
  });

  test('print uses light ink on white, not the dark theme', () {
    final print = RegExp(r'@media print[^\n]*').firstMatch(css)![0]!;
    expect(print, contains('--bg: #ffffff'));
    expect(print, contains('--fg: #141a2b'));
    expect(print, contains('background: #ffffff'));
  });

  test('nav links draw their focus ring inside the scrolling row', () {
    expect(css, matches(RegExp(r'\.links a:focus-visible\s*\{[^}]*outline-offset:\s*-')));
  });

  test('the nav row fades at the edge on phones so a hidden link is hinted', () {
    expect(css, matches(RegExp(r'@media \(max-width: 879px\)\s*\{[^}]*\.links\s*\{[^}]*mask-image')));
  });
}
