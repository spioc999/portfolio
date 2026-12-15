// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/client.dart';

import 'package:spioc_portfolio/components/birthday.dart' deferred as _birthday;
import 'package:spioc_portfolio/components/birthday_button.dart'
    deferred as _birthday_button;

/// Default [ClientOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.client.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultClientOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ClientOptions get defaultClientOptions => ClientOptions(
  clients: {
    'birthday': ClientLoader(
      (p) => _birthday.Birthday(
        dob: p['dob'] as String,
        introTemplate: p['introTemplate'] as String,
        firstName: p['firstName'] as String,
      ),
      loader: _birthday.loadLibrary,
    ),
    'birthday_button': ClientLoader(
      (p) => _birthday_button.BirthdayButton(
        dob: p['dob'] as String,
        label: p['label'] as String,
      ),
      loader: _birthday_button.loadLibrary,
    ),
  },
);
