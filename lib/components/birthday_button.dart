/// Runs in the browser (`@client`): on the birthday, by the visitor's local
/// date, shows a button under the name that starts CSS confetti. The server
/// renders only the empty wrapper.
library;

import 'dart:math';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import '../content/birthday_info.dart';

@client
class BirthdayButton extends StatelessComponent {
  const BirthdayButton({required this.dob, required this.label, super.key});

  /// Date of birth, `YYYY-MM-DD`.
  final String dob;
  final String label;

  @override
  Component build(BuildContext context) {
    return div([
      if (kIsWeb && birthdayInfo(DateTime.parse(dob), DateTime.now()).isBirthday)
        button(classes: 'birthday-line', onClick: _confetti, [
          Component.text(label),
          span(classes: 'party', attributes: {'aria-hidden': 'true'}, [Component.text('🎉')]),
        ]),
    ]);
  }
}

const _confettiCss =
    '@keyframes confetti-fall{to{transform:translateY(105vh) rotate(720deg)}}'
    '.confetti{position:fixed;top:-16px;width:8px;height:14px;z-index:10;'
    'pointer-events:none;animation:confetti-fall 3s linear forwards}';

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
