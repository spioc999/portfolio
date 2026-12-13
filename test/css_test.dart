import 'dart:io';

import 'package:test/test.dart';

void main() {
  final css = File('web/styles.css').readAsStringSync();

  test('printing shows sections that were waiting to be revealed', () {
    expect(css, matches(RegExp(r'@media print[^\n]*\.pre\s*\{[^}]*opacity:\s*1')));
  });

  test('hobby labels are never hidden off the tile', () {
    final strip = RegExp(r'\.strip span[^{]*\{[^}]*\}').allMatches(css).map((m) => m[0]!).join('\n');
    expect(strip, isNot(contains('translateY(100%)')));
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

  test('the compact CV button padding for small screens beats the base rule', () {
    expect(css, contains('.nav .button.compact { min-width: 0; padding: 8px 10px; }'));
  });
}
