import 'dart:io';

import 'package:test/test.dart';

void main() {
  final css = File('web/styles.css').readAsStringSync();

  test('printing shows sections that were waiting to be revealed', () {
    expect(css, matches(RegExp(r'@media print[^\n]*\.pre\s*\{[^}]*opacity:\s*1')));
  });

  test('the photo strip is gone', () {
    expect(css, isNot(contains('.strip')));
  });

  test('hobby tile animations only exist where motion is allowed', () {
    expect(css, contains('.tile.play'));
    final outside = css.replaceAll(RegExp(r'@media \(prefers-reduced-motion: no-preference\) \{\n(?:  [^\n]*\n)*\}'), '');
    expect(outside, isNot(contains('.tile.play')));
  });

  test('printing opens the collapsed company groups even without JavaScript', () {
    expect(css, matches(RegExp(r'@media print[^\n]*\.co::details-content[^}]*content-visibility:\s*visible')));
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
