import 'dart:io';

import 'package:test/test.dart';

List<String> sectionIds(String path) =>
    RegExp(r'<h2 id="([a-z]+)"').allMatches(File(path).readAsStringSync()).map((m) => m[1]!).toList();

void main() {
  const order = ['about', 'experience', 'projects', 'skills', 'education'];

  for (final (lang, path) in [('English', 'content/index.md'), ('Italian', 'content/it/index.md')]) {
    test('$lang page lists the sections in the order with About first', () {
      expect(sectionIds(path), order);
    });
  }
}
