import 'package:spioc_portfolio/content/format_period.dart';
import 'package:test/test.dart';

void main() {
  test('same year shows the year twice', () {
    expect(formatPeriod('2021-03', '2021-09', 'en', 'Present'), 'MAR 2021 - SEP 2021');
    expect(formatPeriod('2019-03', '2019-07', 'it', 'Presente'), 'MAR 2019 - LUG 2019');
  });
  test('different years show both', () {
    expect(formatPeriod('2020-10', '2021-02', 'en', 'Present'), 'OCT 2020 - FEB 2021');
    expect(formatPeriod('2020-09', '2022-11', 'it', 'Presente'), 'SET 2020 - NOV 2022');
  });
  test('open end shows present', () {
    expect(formatPeriod('2023-01', null, 'en', 'Present'), 'JAN 2023 - PRESENT');
    expect(formatPeriod('2022-11', null, 'it', 'Presente'), 'NOV 2022 - PRESENTE');
  });
  test('short and multi-year periods', () {
    expect(formatPeriod('2019-08', '2019-09', 'it', 'Presente'), 'AGO 2019 - SET 2019');
    expect(formatPeriod('2015-11', '2018-06', 'it', 'Presente'), 'NOV 2015 - GIU 2018');
  });
}
