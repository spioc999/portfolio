/// `44.8015° N, 10.3279° E`; with [comma] the decimal point is a comma (Italian).
String formatCoordinates(double lat, double lon, {bool comma = false}) {
  final text = '${lat.abs().toStringAsFixed(4)}° ${lat >= 0 ? 'N' : 'S'}, ${lon.abs().toStringAsFixed(4)}° ${lon >= 0 ? 'E' : 'W'}';
  return comma ? text.replaceAll('.', ',') : text;
}

/// Google Maps link with a pin on the point and the view at [zoom] (12 shows the whole city). The zoom has to be
/// in the `@lat,lon,<zoom>z` part: a `z` query parameter is ignored when the query is a coordinate.
String mapsUrl(double lat, double lon, {int zoom = 12}) => 'https://www.google.com/maps/place/$lat,$lon/@$lat,$lon,${zoom}z';
