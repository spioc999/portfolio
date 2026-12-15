import 'package:spioc_portfolio/content/coordinates.dart';
import 'package:test/test.dart';

void main() {
  test('formats north-east coordinates', () {
    expect(formatCoordinates(44.8015, 10.3279), '44.8015° N, 10.3279° E');
  });

  test('uses a decimal comma on request', () {
    expect(formatCoordinates(38.0176, 12.5365, comma: true), '38,0176° N, 12,5365° E');
  });

  test('names the south and west hemispheres', () {
    expect(formatCoordinates(-33.8688, -70.6693), '33.8688° S, 70.6693° W');
  });

  test('builds a maps link', () {
    expect(mapsUrl(44.8015, 10.3279), 'https://www.google.com/maps/place/44.8015,10.3279/@44.8015,10.3279,12z');
  });
}
