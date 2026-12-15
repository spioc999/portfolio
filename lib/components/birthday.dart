/// Runs in the browser (`@client`): it recomputes the age in the intro from the
/// visitor's local date. The server renders the same markup with the build-day
/// age, so the page has the full text without JavaScript.
library;

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../content/birthday_info.dart';

@client
class Birthday extends StatefulComponent {
  const Birthday({
    required this.dob,
    required this.introTemplate,
    required this.firstName,
    super.key,
  });

  /// Date of birth, `YYYY-MM-DD`.
  final String dob;

  /// Paragraphs separated by `\n`, with `{firstName}` and `{age}` placeholders.
  final String introTemplate;
  final String firstName;

  @override
  State<Birthday> createState() => _BirthdayState();
}

class _BirthdayState extends State<Birthday> {
  @override
  Component build(BuildContext context) {
    final info = birthdayInfo(DateTime.parse(component.dob), DateTime.now());
    final text = component.introTemplate
        .replaceAll('{firstName}', component.firstName)
        .replaceAll('{age}', '${info.age}');
    return div(classes: 'intro', [
      for (final paragraph in text.split('\n')) p([Component.text(paragraph)]),
    ]);
  }
}
