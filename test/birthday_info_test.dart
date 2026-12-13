import 'package:spioc_portfolio/content/birthday_info.dart';
import 'package:test/test.dart';

void main() {
  final dob = DateTime(1999, 10, 20);
  test('around the birthday', () {
    expect(birthdayInfo(dob, DateTime(2026, 10, 19)), (age: 26, isBirthday: false));
    expect(birthdayInfo(dob, DateTime(2026, 10, 20)), (age: 27, isBirthday: true));
    expect(birthdayInfo(dob, DateTime(2026, 10, 21)), (age: 27, isBirthday: false));
    expect(birthdayInfo(dob, DateTime(2026, 12, 31)), (age: 27, isBirthday: false));
    expect(birthdayInfo(dob, DateTime(2027, 1, 1)), (age: 27, isBirthday: false));
  });
  test('29 February birthday', () {
    final leap = DateTime(2000, 2, 29);
    expect(birthdayInfo(leap, DateTime(2027, 2, 27)), (age: 26, isBirthday: false));
    expect(birthdayInfo(leap, DateTime(2027, 2, 28)), (age: 27, isBirthday: true));
    expect(birthdayInfo(leap, DateTime(2028, 2, 28)), (age: 27, isBirthday: false));
    expect(birthdayInfo(leap, DateTime(2028, 2, 29)), (age: 28, isBirthday: true));
  });
}
