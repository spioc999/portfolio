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
  final roles = [
    for (final company in profile['experiences'] as List)
      for (final role in (company as Map)['roles'] as List) {...(role as Map), 'company': company['id']},
  ];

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
          'moreHobbies',
          'projects',
          'otherExperiences',
          'educations',
        ]) {
          final ids = [for (final item in profile[list] as List) (item as Map)['id']];
          expect(section(list).keys.toSet(), ids.toSet(), reason: list);
        }
      });

      test('experiences have text for every role of every company', () {
        final ids = {for (final c in roles) c['id']};
        expect(section('experiences').keys.toSet(), ids);
        // Only roles may leave out a description (the newest role has none yet).
        for (final id in ids) {
          expect((section('experiences')[id] as Map)['role'], isA<String>(), reason: '$id.role');
        }
      });

      test('localities, working types and project links exist', () {
        final places = section('places').keys.toSet();
        final types = section('workingType').keys.toSet();
        for (final items in [roles, profile['otherExperiences'] as List]) {
          {
            for (final item in items) {
              final m = item as Map;
              if (m['locality'] != null) expect(places, contains(m['locality']), reason: '${m['id']}.locality');
              if (m['workingType'] != null) {
                expect(types, contains(m['workingType']), reason: '${m['id']}.workingType');
              }
            }
          }
        }
        for (final p in profile['projects'] as List) {
          final m = p as Map;
          final labels = ((section('projects')[m['id']] as Map)['links'] as Map).keys.toSet();
          expect(labels, {for (final l in m['links'] as List) (l as Map)['id']}, reason: '${m['id']}.links');
        }
      });
    });
  }
}
