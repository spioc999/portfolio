// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/server.dart';
import 'package:spioc_portfolio/components/birthday.dart' as _birthday;
import 'package:spioc_portfolio/components/birthday_button.dart'
    as _birthday_button;

/// Default [ServerOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.server.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultServerOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ServerOptions get defaultServerOptions => ServerOptions(
  clientId: 'main.client.dart.js',
  clients: {
    _birthday.Birthday: ClientTarget<_birthday.Birthday>(
      'birthday',
      params: __birthdayBirthday,
    ),
    _birthday_button.BirthdayButton:
        ClientTarget<_birthday_button.BirthdayButton>(
          'birthday_button',
          params: __birthday_buttonBirthdayButton,
        ),
  },
  styles: () => [],
);

Map<String, Object?> __birthdayBirthday(_birthday.Birthday c) => {
  'dob': c.dob,
  'introTemplate': c.introTemplate,
  'firstName': c.firstName,
};
Map<String, Object?> __birthday_buttonBirthdayButton(
  _birthday_button.BirthdayButton c,
) => {'dob': c.dob, 'label': c.label};
