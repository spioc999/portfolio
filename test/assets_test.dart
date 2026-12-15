import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('every image named in profile.yaml exists under web/', () {
    final profile = File('content/_data/profile.yaml').readAsStringSync();
    final paths = RegExp(r'/images/[A-Za-z0-9_.-]+').allMatches(profile).map((m) => m[0]!).toSet();
    expect(paths, isNotEmpty);
    for (final path in paths) {
      expect(File('web$path').existsSync(), isTrue, reason: path);
    }
  });

  test('every hobby has a scene to draw', () {
    final profile = File('content/_data/profile.yaml').readAsStringSync();
    final ids = RegExp(r'\{ id: (\w+) \}').allMatches(profile.split('hobbies:')[1].split('projects:')[0]).map((m) => m[1]!);
    expect(ids, isNotEmpty);
    for (final id in ids) {
      expect(File('web/icons/hobbies/$id.svg').existsSync(), isTrue, reason: id);
    }
  });
}
