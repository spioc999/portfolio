import 'package:spioc_portfolio/content/coordinates.dart';
import 'package:test/test.dart';

void main() {
  test('builds a maps link', () {
    expect(mapsUrl(44.8015, 10.3279), 'https://www.google.com/maps/place/44.8015,10.3279/@44.8015,10.3279,12z');
  });
}
