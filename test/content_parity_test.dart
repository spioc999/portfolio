import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

Object? load(String name) => loadYaml(File('content/_data/$name.yaml').readAsStringSync());

/// Dotted key paths of every map in [node], e.g. `ui.sections.about`.
Set<String> keyPaths(Object? node, [String prefix = '']) {
  if (node is! Map) return {};
  return {
    for (final e in node.entries) ...[
      '$prefix${e.key}',
      ...keyPaths(e.value, '$prefix${e.key}.'),
    ],
  };
}

void main() {
  final en = load('en') as Map;
  final it = load('it') as Map;
  final profile = load('profile') as Map;

  test('en and it have the same key paths', () {
    final e = keyPaths(en), i = keyPaths(it);
    expect(e.difference(i), isEmpty, reason: 'in en only');
    expect(i.difference(e), isEmpty, reason: 'in it only');
  });

  for (final locale in {'en': en, 'it': it}.entries) {
    group('${locale.key} covers profile.yaml', () {
      Map section(String name) => locale.value[name] as Map;

      test('lists with translated text have an entry for every id', () {
        for (final list in [
          'softSkills',
          'hobbies',
          'projects',
          'experiences',
          'otherExperiences',
          'educations',
        ]) {
          final ids = [for (final item in profile[list] as List) (item as Map)['id']];
          expect(section(list).keys.toSet(), ids.toSet(), reason: list);
        }
      });

      test('localities, working types and project links exist', () {
        final places = section('places').keys.toSet();
        final types = section('workingType').keys.toSet();
        for (final list in ['experiences', 'otherExperiences']) {
          for (final item in profile[list] as List) {
            final m = item as Map;
            expect(places, contains(m['locality']), reason: '${m['id']}.locality');
            if (m['workingType'] != null) {
              expect(types, contains(m['workingType']), reason: '${m['id']}.workingType');
            }
          }
        }
        for (final p in profile['projects'] as List) {
          final m = p as Map;
          final labels = ((section('projects')[m['id']] as Map)['links'] as Map).keys.toSet();
          expect(labels, {for (final l in m['links'] as List) (l as Map)['id']}, reason: '${m['id']}.links');
        }
      });

      test('education grade is present exactly when profile says so', () {
        for (final item in profile['educations'] as List) {
          final m = item as Map;
          final has = (section('educations')[m['id']] as Map).containsKey('grade');
          expect(has, m['grade'] == true, reason: '${m['id']}.grade');
        }
      });
    });
  }
}
