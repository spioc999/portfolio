/// Server-only components used as tags in the markdown pages, for example
/// `<Experiences/>`. Each joins `profile.yaml` with the page language's text by `id`.
library;

import 'package:jaspr/jaspr.dart';
import 'package:jaspr_content/jaspr_content.dart';

import '../content/format_period.dart';
import 'birthday.dart';
import 'data.dart';

/// The tags available in `content/**/*.md`.
final List<CustomComponent> contentComponents = [
  CustomComponent(pattern: 'Intro', builder: (_, _, _) => const Intro()),
  CustomComponent(pattern: 'CvLink', builder: (_, _, _) => const CvLink()),
  CustomComponent(pattern: 'TechStack', builder: (_, _, _) => const TechStack()),
  CustomComponent(pattern: 'SoftSkills', builder: (_, _, _) => const SoftSkills()),
  CustomComponent(pattern: 'Hobbies', builder: (_, _, _) => const Hobbies()),
  CustomComponent(pattern: 'Projects', builder: (_, _, _) => const Projects()),
  CustomComponent(pattern: 'Certifications', builder: (_, _, _) => const Certifications()),
  CustomComponent(pattern: 'Experiences', builder: (_, _, _) => const Experiences()),
  CustomComponent(pattern: 'Education', builder: (_, _, _) => const Education()),
];

abstract class _Section extends StatelessComponent {
  const _Section();

  Component render(Ctx c);

  @override
  Component build(BuildContext context) => render(Ctx(context));
}

Component _chip(Component? lead, String label) => el(
  'li',
  classes: 'chip',
  children: [?lead, el('span', children: [txt(label)])],
);

class Intro extends _Section {
  const Intro();

  @override
  Component render(Ctx c) => sectionRow(c.sectionTitle('intro'), [
    Birthday(
      dob: c.profile['dateOfBirth'] as String,
      introTemplate: c.ui['intro'] as String,
      firstName: c.profile['firstName'] as String,
      birthdayLine: c.ui['birthdayLine'] as String,
    ),
  ]);
}

class CvLink extends _Section {
  const CvLink();

  @override
  Component render(Ctx c) => el(
    'div',
    classes: 'cv',
    children: [
      el(
        'a',
        classes: 'button',
        attrs: {'href': c.profile['cv'] as String, 'target': '_blank', 'rel': 'noopener'},
        children: [icon('download'), el('span', children: [txt(c.ui['downloadCv'] as String)])],
      ),
    ],
  );
}

class TechStack extends _Section {
  const TechStack();

  @override
  Component render(Ctx c) => sectionRow(c.sectionTitle('techStack'), [
    el('ul', classes: 'chips', children: [
      for (final tech in c.profile['technologies'] as List)
        _chip(icon((tech as Map)['icon'] as String), tech['name'] as String),
    ]),
  ]);
}

class SoftSkills extends _Section {
  const SoftSkills();

  @override
  Component render(Ctx c) {
    final labels = c.t['softSkills'] as Map;
    return sectionRow(c.sectionTitle('softSkills'), [
      el('ul', classes: 'chips', children: [
        for (final skill in c.profile['softSkills'] as List)
          _chip(
            el('span', classes: 'emoji', attrs: {'aria-hidden': 'true'}, children: [txt((skill as Map)['emoji'] as String)]),
            labels[skill['id']] as String,
          ),
      ]),
    ]);
  }
}

class Hobbies extends _Section {
  const Hobbies();

  @override
  Component render(Ctx c) {
    final labels = c.t['hobbies'] as Map;
    return sectionRow(c.sectionTitle('hobbies'), [
      el('ul', classes: 'hobbies', children: [
        for (final hobby in c.profile['hobbies'] as List)
          el('li', children: [
            el('div', classes: 'ring', children: [
              image((hobby as Map)['image'] as String, '', 156, classes: 'photo'),
            ]),
            el('span', children: [txt(labels[hobby['id']] as String)]),
          ]),
      ]),
    ]);
  }
}

class Projects extends _Section {
  const Projects();

  @override
  Component render(Ctx c) {
    final texts = c.t['projects'] as Map;
    return sectionRow(c.sectionTitle('projects'), [
      el('div', classes: 'cards', children: [
        for (final project in c.profile['projects'] as List)
          _projectCard(c, project as Map, texts[project['id']] as Map),
      ]),
      el(
        'a',
        classes: 'more',
        attrs: {'href': c.profile['projectsUrl'] as String, 'target': '_blank', 'rel': 'noopener'},
        children: [txt('${c.ui['viewMore']} ↗')],
      ),
    ]);
  }

  Component _projectCard(Ctx c, Map project, Map text) {
    final labels = text['links'] as Map;
    return el('article', classes: 'card', children: [
      el('h4', children: [txt(project['title'] as String)]),
      el('p', classes: 'card-links', children: [
        for (final link in project['links'] as List)
          el(
            'a',
            attrs: {'href': (link as Map)['url'] as String, 'target': '_blank', 'rel': 'noopener'},
            children: [txt(labels[link['id']] as String)],
          ),
      ]),
      el('p', children: [txt(text['description'] as String)]),
      el('div', classes: 'card-foot', children: [
        for (final name in project['techIcons'] as List) icon(name as String),
        for (final tag in project['hashtags'] as List) el('span', children: [txt('#$tag')]),
      ]),
    ]);
  }
}

class Certifications extends _Section {
  const Certifications();

  @override
  Component render(Ctx c) => sectionRow(c.sectionTitle('certifications'), [
    el('ul', classes: 'chips', children: [
      for (final cert in c.profile['certifications'] as List)
        _chip(icon((cert as Map)['icon'] as String), cert['label'] as String),
    ]),
  ]);
}

/// A dated entry: period on the left, logo, title, subtitle and description on the right.
Component _entry({
  required Component period,
  required String logo,
  required String title,
  required Component subtitle,
  List<String> meta = const [],
  required String description,
}) => el('article', classes: 'item', children: [
  el('div', classes: 'when', children: [period]),
  el('div', classes: 'what', children: [
    image(logo, '', 54, classes: 'org-logo'),
    el('div', children: [
      el('h3', classes: 'role', children: [txt(title)]),
      el('p', classes: 'company', children: [subtitle]),
      if (meta.isNotEmpty) el('p', classes: 'meta', children: [txt(meta.join(' - '))]),
      el('div', classes: 'desc', children: [markdown(description)]),
    ]),
  ]),
]);

Component _period(Ctx c, String start, String? end) => el('time', children: [
  txt('${periodStart(start, end, c.lang)} - '),
  if (end == null)
    el('span', classes: 'accent', children: [txt(periodEnd(null, c.lang, c.ui['present'] as String))])
  else
    txt(periodEnd(end, c.lang, '')),
]);

class Experiences extends _Section {
  const Experiences();

  @override
  Component render(Ctx c) => el('div', classes: 'entries', children: [
    ..._items(c, 'experiences'),
    el('h3', classes: 'row-title other', children: [txt(c.ui['otherExperiences'] as String)]),
    ..._items(c, 'otherExperiences'),
  ]);

  List<Component> _items(Ctx c, String list) {
    final texts = c.t[list] as Map;
    final places = c.t['places'] as Map;
    final types = c.t['workingType'] as Map;
    return [
      for (final e in c.profile[list] as List)
        _entry(
          period: _period(c, (e as Map)['start'] as String, e['end'] as String?),
          logo: e['logo'] as String,
          title: (texts[e['id']] as Map)['role'] as String,
          subtitle: el('span', children: [
            txt('@ '),
            el('a', attrs: {'href': e['companyUrl'] as String, 'target': '_blank', 'rel': 'noopener'}, children: [txt(e['company'] as String)]),
          ]),
          meta: [
            places[e['locality']] as String,
            if (e['workingType'] != null) types[e['workingType']] as String,
          ],
          description: (texts[e['id']] as Map)['description'] as String,
        ),
    ];
  }
}

class Education extends _Section {
  const Education();

  @override
  Component render(Ctx c) {
    final texts = c.t['educations'] as Map;
    return el('div', classes: 'entries', children: [
      for (final e in c.profile['educations'] as List)
        _entry(
          period: _period(c, (e as Map)['start'] as String, e['end'] as String?),
          logo: e['logo'] as String,
          title: (texts[e['id']] as Map)['degree'] as String,
          subtitle: el('span', children: [
            txt('@ '),
            el('a', attrs: {'href': e['instituteUrl'] as String, 'target': '_blank', 'rel': 'noopener'}, children: [txt((texts[e['id']] as Map)['institute'] as String)]),
          ]),
          meta: [
            if ((texts[e['id']] as Map)['grade'] case final String grade)
              (c.ui['grade'] as String).replaceAll('{grade}', grade),
          ],
          description: (texts[e['id']] as Map)['description'] as String,
        ),
    ]);
  }
}
