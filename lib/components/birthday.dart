/// The only component that runs in the browser (`@client`): it recomputes the
/// age from the visitor's local date and, on the birthday, shows a line that
/// starts CSS confetti. The server renders the same markup with the build-day
/// age, so the page has the full text without JavaScript.
library;

import 'dart:math';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import '../content/birthday_info.dart';

@client
class Birthday extends StatefulComponent {
  const Birthday({
    required this.dob,
    required this.introTemplate,
    required this.firstName,
    required this.birthdayLine,
    super.key,
  });

  /// Date of birth, `YYYY-MM-DD`.
  final String dob;

  /// Paragraphs separated by `\n`, with `{firstName}` and `{age}` placeholders.
  final String introTemplate;
  final String firstName;
  final String birthdayLine;

  @override
  State<Birthday> createState() => _BirthdayState();
}

const _confettiCss =
    '@keyframes confetti-fall{to{transform:translateY(105vh) rotate(720deg)}}'
    '.confetti{position:fixed;top:-16px;width:8px;height:14px;z-index:10;'
    'pointer-events:none;animation:confetti-fall 3s linear forwards}';

class _BirthdayState extends State<Birthday> {
  @override
  Component build(BuildContext context) {
    final info = birthdayInfo(DateTime.parse(component.dob), DateTime.now());
    final text = component.introTemplate
        .replaceAll('{firstName}', component.firstName)
        .replaceAll('{age}', '${info.age}');
    return div(classes: 'intro', [
      for (final paragraph in text.split('\n')) p([Component.text(paragraph)]),
      if (kIsWeb && info.isBirthday)
        button(
          classes: 'birthday-line',
          onClick: _confetti,
          [Component.text(component.birthdayLine)],
        ),
    ]);
  }

  void _confetti() {
    if (!kIsWeb) return;
    final doc = web.document;
    if (doc.getElementById('confetti-style') == null) {
      final style = doc.createElement('style')..id = 'confetti-style';
      style.textContent = _confettiCss;
      doc.head!.append(style);
    }
    if (web.window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
    final random = Random();
    for (var i = 0; i < 50; i++) {
      final piece = doc.createElement('span') as web.HTMLElement;
      piece.className = 'confetti';
      piece.style
        ..setProperty('left', '${random.nextInt(100)}vw')
        ..setProperty('background', 'hsl(${random.nextInt(360)},80%,60%)')
        ..setProperty('animation-delay', '${random.nextDouble() * 0.6}s')
        ..setProperty('animation-duration', '${2 + random.nextDouble() * 1.5}s');
      piece.addEventListener('animationend', ((web.Event _) => piece.remove()).toJS);
      doc.body!.append(piece);
    }
  }
}
