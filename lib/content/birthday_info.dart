/// Age in full years and whether [now] is the birthday (day and month of [dob]).
///
/// A 29 February birthday counts as 28 February in non-leap years.
({int age, bool isBirthday}) birthdayInfo(DateTime dob, DateTime now) {
  var month = dob.month, day = dob.day;
  if (month == 2 && day == 29 && !_isLeap(now.year)) day = 28;
  final before = now.month < month || (now.month == month && now.day < day);
  return (
    age: now.year - dob.year - (before ? 1 : 0),
    isBirthday: now.month == month && now.day == day,
  );
}

bool _isLeap(int y) => (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;
