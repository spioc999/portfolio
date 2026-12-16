import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_content/jaspr_content.dart';

import '../components/birthday_button.dart';
import '../components/data.dart';
import '../content/coordinates.dart';

const siteUrl = 'https://spioc999.github.io';

/// Runs in `<head>` before the first paint so the saved theme shows with no
/// flash. Order: `theme` (this site), `flutter.themeMode` (the old Flutter app,
/// so returning visitors keep their choice), then dark.
const _themeScript = '''
(function(){try{var t=localStorage.getItem('theme');
if(t!=='dark'&&t!=='light'){try{t=JSON.parse(localStorage.getItem('flutter.themeMode'))}catch(e){t=null}}
if(t!=='dark'&&t!=='light'){t='dark'}
document.documentElement.dataset.theme=t}catch(e){}})();''';

/// The `hreflang` URL of a page path (`/` or `/it`): absolute, with a trailing slash.
String _absolute(String path) => '$siteUrl${path.endsWith('/') ? path : '$path/'}';

/// The words of the name with the index of their first letter across the whole name.
List<(String, int)> _nameWords(String first, String last) => [(first, 0), (last, first.length)];

/// One `<i class="ch">` per character, hidden from screen readers (the `.sr` span has the word).
/// `--i` is the letter's position in the name; the CSS uses it to stagger the entrance.
Component _letters(String word, int offset) => el('span', classes: 'letters', attrs: {'aria-hidden': 'true'}, children: [
  for (var i = 0; i < word.length; i++)
    // A space stays plain text: inside an inline-block it would collapse, and this way the name can still wrap there.
    if (word[i] == ' ') txt(' ') else el('i', classes: 'ch', attrs: {'style': '--i:${offset + i}'}, children: [txt(word[i])]),
]);

/// The language menu: a `<details>` with two real links, so it works without JavaScript.
/// `theme.js` closes it on Escape and on a click outside. The page language is the one shown.
Component _languageMenu(String lang, String label) {
  const languages = [('en', 'English', '/'), ('it', 'Italiano', '/it/')];
  return el('details', classes: 'lang-menu', children: [
    el('summary', attrs: {'aria-label': '$label: ${lang.toUpperCase()}'}, children: [txt(lang.toUpperCase())]),
    el('ul', children: [
      for (final (code, name, href) in languages)
        el('li', children: [
          el('a', attrs: {
            'href': href,
            'hreflang': code,
            'lang': code,
            if (code == lang) 'aria-current': 'true',
          }, children: [txt(name)]),
        ]),
    ]),
  ]);
}

/// A hero line: icon, "Lives in" (read by screen readers only) and the place as a map link.
Component _place(Map place, Map text, String mapLabel) {
  final (lat, lon) = ((place['lat'] as num).toDouble(), (place['lon'] as num).toDouble());
  return el('li', children: [
    icon(place['icon'] as String),
    el('span', classes: 'sr', children: [txt('${text['label']}: ')]),
    el('a', attrs: {'href': mapsUrl(lat, lon), 'target': '_blank', 'rel': 'noopener', 'title': mapLabel}, children: [txt(text['name'] as String)]),
  ]);
}

class PortfolioLayout extends PageLayoutBase {
  const PortfolioLayout();

  @override
  Pattern get name => 'portfolio';

  @override
  Iterable<Component> buildHead(Page page) sync* {
    yield Component.element(tag: 'script', children: [RawText(_themeScript)]);
    yield* super.buildHead(page);

    final lang = page.data.page['lang'] as String;
    final self = _absolute(page.url);
    yield link(rel: 'canonical', href: self);
    yield link(rel: 'alternate', attributes: {'hreflang': 'en'}, href: '$siteUrl/');
    yield link(rel: 'alternate', attributes: {'hreflang': 'it'}, href: '$siteUrl/it/');
    yield link(rel: 'alternate', attributes: {'hreflang': 'x-default'}, href: '$siteUrl/');
    yield meta(attributes: {'property': 'og:url'}, content: self);
    yield meta(attributes: {'property': 'og:type'}, content: 'website');
    yield meta(attributes: {'property': 'og:locale'}, content: lang == 'it' ? 'it_IT' : 'en_US');

    yield meta(name: 'theme-color', content: '#0a0d14');
    yield link(rel: 'manifest', href: '/manifest.json');
    yield link(rel: 'icon', type: 'image/png', href: '/favicon.png');
    for (final size in [16, 32, 96]) {
      yield link(rel: 'icon', type: 'image/png', attributes: {'sizes': '${size}x$size'}, href: '/icons/favicon-${size}x$size.png');
    }
    for (final size in [57, 60, 72, 76, 114, 120, 144, 152, 180]) {
      yield link(rel: 'apple-touch-icon', attributes: {'sizes': '${size}x$size'}, href: '/icons/apple-icon-${size}x$size.png');
    }
    yield Component.element(tag: 'link', attributes: {
      'rel': 'preload',
      'href': '/fonts/Manrope-Variable.woff2',
      'as': 'font',
      'type': 'font/woff2',
      'crossorigin': '',
    });
    yield link(rel: 'stylesheet', href: '/styles.css');
    yield Component.element(tag: 'script', attributes: {'src': '/theme.js', 'defer': ''});
    yield Component.element(tag: 'script', attributes: {'src': '/motion.js', 'defer': ''});
  }

  @override
  Component buildBody(Page page, Component child) {
    final lang = page.data.page['lang'] as String;
    // The page has <base href="/">, so a bare #id would resolve against the English page.
    final self = page.url.endsWith('/') ? page.url : '${page.url}/';
    final profile = page.data['profile'] as Map;
    final t = page.data[lang] as Map;
    final ui = t['ui'] as Map;
    final sections = ui['sections'] as Map;
    final builtWith = profile['builtWith'] as Map;
    final photo = profile['photo'] as Map;

    final contacts = [
      for (final contact in profile['contacts'] as List)
        el('li', children: [
          el('a', attrs: {
            'href': (contact as Map)['url'] as String,
            'target': '_blank',
            'rel': 'me noopener',
            'aria-label': contact['id'] as String,
          }, children: [icon(contact['icon'] as String)]),
        ]),
    ];

    return Component.fragment([
      // The light that follows the pointer across the page, under the content (motion.js).
      el('div', classes: 'backlight', attrs: {'aria-hidden': 'true'}),
      el('header', classes: 'nav', children: [
        // `#` alone scrolls to the top; the old `#top` pointed at this sticky bar, which is already in view.
        el('a', classes: 'logo', attrs: {'href': '$self#', 'aria-label': profile['initials'] as String}, children: [txt(profile['initials'] as String)]),
        el('nav', classes: 'links', attrs: {'aria-label': 'Sections'}, children: [
          for (final id in ['about', 'experience', 'projects', 'skills', 'education'])
            el('a', attrs: {'href': '$self#$id'}, children: [txt(sections[id] as String)]),
        ]),
        el('div', classes: 'tools', children: [
          _languageMenu(lang, ui['languageMenu'] as String),
          // A switch: checked means dark. Hidden (but keeping its space) until theme.js sets the state.
          el('button', classes: 'switch', attrs: {
            'id': 'theme-toggle',
            'type': 'button',
            'role': 'switch',
            'aria-checked': 'true',
            'aria-label': ui['themeTooltip'] as String,
            'data-pending': '',
          }, children: [
            el('span', classes: 'knob', children: [
              el('span', classes: 'icon-dark', children: [icon('dark_mode')]),
              el('span', classes: 'icon-light', children: [icon('light_mode')]),
            ]),
          ]),
        ]),
      ]),
      el('section', classes: 'hero', children: [
        el('div', classes: 'hero-text', children: [
          el('h1', classes: 'name', children: [
            for (final (word, offset) in _nameWords(profile['firstName'] as String, profile['lastName'] as String))
              el('span', classes: 'word', children: [
                el('span', classes: 'sr', children: [txt(word)]),
                _letters(word, offset),
              ]),
          ]),
          el('p', classes: 'tagline', children: [txt(ui['tagline'] as String)]),
          BirthdayButton(dob: profile['dateOfBirth'] as String, label: ui['birthdayLine'] as String),
          el('ul', classes: 'places', children: [
            for (final place in profile['locations'] as List)
              _place(place as Map, ui['where'][place['id']] as Map, ui['mapLink'] as String),
            el('li', children: [
              icon('mail'),
              el('a', attrs: {'href': 'mailto:${profile['email']}'}, children: [txt(profile['email'] as String)]),
            ]),
          ]),
          el('ul', classes: 'contacts', children: contacts),
        ]),
        // A medal: click turns it over. The light orbits it and follows the pointer while it is over the photo.
        el('div', classes: 'portrait', children: [
          el('button', classes: 'medal', attrs: {'type': 'button', 'aria-pressed': 'false', 'aria-label': ui['photoFlip'] as String}, children: [
            el('span', classes: 'face front', children: [
              image(
                photo['src'] as String,
                '${profile['firstName']} ${profile['lastName']}',
                260,
                lazy: false,
                priority: 'high',
                srcset: '${photo['small']} 512w, ${photo['src']} 1024w',
                sizes: '(min-width: 760px) 260px, 240px',
              ),
            ]),
            el('span', classes: 'face back', children: [
              image(
                photo['back'] as String,
                ui['photoBackAlt'] as String,
                260,
                lazy: false,
                srcset: '${photo['backSmall']} 512w, ${photo['back']} 1024w',
                sizes: '(min-width: 760px) 260px, 240px',
              ),
            ]),
          ]),
        ]),
      ]),
      el('main', children: [child]),
      el('footer', children: [
        el('ul', classes: 'contacts', children: contacts),
        el('p', children: [
          txt(ui['footerBefore'] as String),
          extLink(builtWith['url'] as String, [txt(builtWith['name'] as String)]),
          txt(ui['footerAfter'] as String),
        ]),
      ]),
    ]);
  }
}
