/// Month abbreviations, upper-cased on output (same as `intl`'s `MMM`).
const _months = {
  'en': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
  'it': ['gen', 'feb', 'mar', 'apr', 'mag', 'giu', 'lug', 'ago', 'set', 'ott', 'nov', 'dic'],
};

({int year, int month}) _ym(String s) {
  final p = s.split('-');
  return (year: int.parse(p[0]), month: int.parse(p[1]));
}

String _month(String lang, int month) => _months[lang]![month - 1].toUpperCase();

/// Start of a period (`YYYY-MM`). The year is left out when [end] is in the
/// same year, as on the Flutter site: `MAR` for Mar-Sep 2021, `NOV 2022` otherwise.
String periodStart(String start, String? end, String lang) {
  final s = _ym(start);
  if (end != null && _ym(end).year == s.year) return _month(lang, s.month);
  return '${_month(lang, s.month)} ${s.year}';
}

/// End of a period: `SEP 2021`, or [present] (upper-cased) when [end] is null.
String periodEnd(String? end, String lang, String present) {
  if (end == null) return present.toUpperCase();
  final e = _ym(end);
  return '${_month(lang, e.month)} ${e.year}';
}

String formatPeriod(String start, String? end, String lang, String present) =>
    '${periodStart(start, end, lang)} - ${periodEnd(end, lang, present)}';
