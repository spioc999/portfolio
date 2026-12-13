import 'dart:io';

import 'package:test/test.dart';

void main() {
  final css = File('web/styles.css').readAsStringSync();

  test('printing shows sections that were waiting to be revealed', () {
    expect(css, matches(RegExp(r'@media print\s*\{[^}]*\.pre[^}]*opacity:\s*1')));
  });

  test('hobby labels are never hidden off the tile', () {
    final strip = RegExp(r'\.strip span[^{]*\{[^}]*\}').allMatches(css).map((m) => m[0]!).join('\n');
    expect(strip, isNot(contains('translateY(100%)')));
  });
}
