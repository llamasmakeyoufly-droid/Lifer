import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

/// A place's boundary, from a GeoJSON Polygon or MultiPolygon, for telling
/// whether a sighting's coordinates fall inside it.
class GeoArea {
  new _(
    this._rings, {
    required this.minLat,
    required this.minLng,
    required this.maxLat,
    required this.maxLng,
  });

  /// Parses a GeoJSON geometry, given as a map or as JSON text. Returns null
  /// for anything but a Polygon or MultiPolygon with at least one ring.
  static GeoArea? fromGeoJson(Object? geometry) {
    var value = geometry;
    if (value is String) {
      try {
        value = jsonDecode(value);
      } on FormatException {
        return null;
      }
    }
    if (value is! Map) return null;
    final coordinates = value['coordinates'];
    final polygons = switch (value['type']) {
      'Polygon' => [coordinates],
      'MultiPolygon' when coordinates is List => coordinates,
      _ => const <Object?>[],
    };

    final rings = <Float64List>[];
    var minLat = double.infinity;
    var minLng = double.infinity;
    var maxLat = double.negativeInfinity;
    var maxLng = double.negativeInfinity;
    for (final polygon in polygons) {
      if (polygon is! List) continue;
      for (final ring in polygon) {
        if (ring is! List || ring.length < 3) continue;
        // Longitude and latitude, interleaved.
        final points = Float64List(ring.length * 2);
        var n = 0;
        for (final position in ring) {
          if (position is! List || position.length < 2) continue;
          final lng = (position[0] as num).toDouble();
          final lat = (position[1] as num).toDouble();
          points[n++] = lng;
          points[n++] = lat;
          minLat = math.min(minLat, lat);
          maxLat = math.max(maxLat, lat);
          minLng = math.min(minLng, lng);
          maxLng = math.max(maxLng, lng);
        }
        if (n >= 6) rings.add(Float64List.sublistView(points, 0, n));
      }
    }
    if (rings.isEmpty) return null;
    return GeoArea._(rings, minLat: minLat, minLng: minLng, maxLat: maxLat, maxLng: maxLng);
  }

  final List<Float64List> _rings;

  /// The bounding box.
  final double minLat;
  final double minLng;
  final double maxLat;
  final double maxLng;

  /// Whether the point lies inside. Rings are combined by the even–odd rule,
  /// so holes (a lake, an enclave) count as outside.
  bool contains(double latitude, double longitude) {
    if (latitude < minLat || latitude > maxLat || longitude < minLng || longitude > maxLng) {
      return false;
    }
    var inside = false;
    for (final ring in _rings) {
      final n = ring.length;
      for (var i = 0, j = n - 2; i < n; j = i, i += 2) {
        final xi = ring[i];
        final yi = ring[i + 1];
        final xj = ring[j];
        final yj = ring[j + 1];
        if ((yi > latitude) != (yj > latitude) &&
            longitude < (xj - xi) * (latitude - yi) / (yj - yi) + xi) {
          inside = !inside;
        }
      }
    }
    return inside;
  }
}
