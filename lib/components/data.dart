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

/// One tile per hobby: a small inline SVG scene (`web/icons/hobbies/<id>.svg`) that
/// `motion.js` plays when it scrolls into view, and the label. Static without JavaScript.
Component hobbyTiles(Map profile, Map labels) => el('ul', classes: 'tiles', children: [
  for (final hobby in profile['hobbies'] as List)
    el('li', classes: 'tile', children: [
      RawText(File('web/icons/hobbies/${(hobby as Map)['id']}.svg').readAsStringSync().trim()),
      el('span', children: [txt(labels[hobby['id']] as String)]),
    ]),
]);

/// `<img>` with a fixed square size, so the layout does not shift while it loads.
/// [srcset] and [sizes] let small screens fetch a smaller file.
Component image(
  String src,
  String alt,
  int size, {
  bool lazy = true,
  String? priority,
  String? classes,
  String? srcset,
  String? sizes,
}) => el(
  'img',
  classes: classes,
  attrs: {
    'src': src,
    'alt': alt,
    if (srcset != null) 'srcset': srcset,
    if (sizes != null) 'sizes': sizes,
    'width': '$size',
    'height': '$size',
    if (lazy) 'loading': 'lazy',
    if (priority != null) 'fetchpriority': priority,
    'decoding': 'async',
  },
);

/// A quiet label (`h3.group-title`) above a block of content.
Component group(String title, List<Component> body) => el('div', classes: 'group', children: [
  el('h3', classes: 'group-title', children: [txt(title)]),
  ...body,
]);
