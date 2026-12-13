/// Server-only helpers shared by the section components (they read
/// `context.page`, which throws in the browser, and read files).
library;

import 'dart:io';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_content/jaspr_content.dart';
import 'package:markdown/markdown.dart' as md;

/// Everything a section component needs about the page being rendered.
class Ctx {
  Ctx(BuildContext context) {
    final page = context.page;
    lang = page.data.page['lang'] as String;
    profile = page.data['profile'] as Map;
    t = page.data[lang] as Map;
  }

  late final String lang;
  late final Map profile;

  /// The translated text for [lang] (`en.yaml` or `it.yaml`).
  late final Map t;

  Map get ui => t['ui'] as Map;
  String sectionTitle(String key) => (ui['sections'] as Map)[key] as String;
}

/// A generic element; keeps the components free of per-tag APIs.
Component el(
  String tag, {
  String? classes,
  Map<String, String>? attrs,
  List<Component> children = const [],
}) => Component.element(tag: tag, classes: classes, attributes: attrs, children: children);

/// An external link that opens in a new tab.
Component extLink(String href, List<Component> children, {String? classes}) =>
    el('a', classes: classes, attrs: {'href': href, 'target': '_blank', 'rel': 'noopener'}, children: children);

/// `@ <link>` line under an entry title.
Component companyLine(String url, String name) =>
    el('span', children: [txt('@ '), extLink(url, [txt(name)])]);

Component txt(String s) => Component.text(s);

/// Markdown (from the YAML files) to HTML, at build time.
Component markdown(String source) => RawText(md.markdownToHtml(source));

final _svgCache = <String, String>{};

/// Inlines `web/icons/svg/<name>.svg` so it takes the text colour.
Component icon(String name) {
  final svg = _svgCache.putIfAbsent(name, () {
    return File('web/icons/svg/$name.svg')
        .readAsStringSync()
        .replaceAll(RegExp(r'<title>.*?</title>'), '')
        .replaceAll(' role="img"', '')
        .replaceFirst('<svg ', '<svg class="icon" aria-hidden="true" focusable="false" fill="currentColor" ');
  });
  return RawText(svg);
}

/// The first four hobbies as photo tiles, shown under the hero.
Component hobbyStrip(Map profile, Map labels) => el('ul', classes: 'strip', children: [
  for (final hobby in (profile['hobbies'] as List).take(4))
    el('li', children: [
      image((hobby as Map)['image'] as String, '', 160),
      el('span', children: [txt(labels[hobby['id']] as String)]),
    ]),
]);

/// `<img>` with a fixed square size, so the layout does not shift while it loads.
Component image(String src, String alt, int size, {bool lazy = true, String? priority, String? classes}) => el(
  'img',
  classes: classes,
  attrs: {
    'src': src,
    'alt': alt,
    'width': '$size',
    'height': '$size',
    if (lazy) 'loading': 'lazy',
    if (priority != null) 'fetchpriority': priority,
    'decoding': 'async',
  },
);

/// The left-title / right-content row used by every section.
Component sectionRow(String title, List<Component> body, {String? classes}) => el(
  'div',
  classes: 'row ${classes ?? ''}'.trim(),
  children: [
    el('h3', classes: 'row-title', children: [txt(title)]),
    el('div', classes: 'row-body', children: body),
  ],
);
