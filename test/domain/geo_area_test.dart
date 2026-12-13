import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/domain/geo_area.dart';

import '../helpers/fakes.dart';

void main() {
  group('GeoArea', () {
    test('a polygon with a hole: the hole is outside', () {
      final area = GeoArea.fromGeoJson({
        'type': 'Polygon',
        'coordinates': [
          [
            [0, 0],
            [10, 0],
            [10, 10],
            [0, 10],
            [0, 0],
          ],
          [
            [4, 4],
            [6, 4],
            [6, 6],
            [4, 6],
            [4, 4],
          ],
        ],
      })!;
      expect(area.contains(2, 2), isTrue);
      expect(area.contains(5, 5), isFalse);
      expect(area.contains(5, 11), isFalse);
      expect((area.minLat, area.minLng, area.maxLat, area.maxLng), (0.0, 0.0, 10.0, 10.0));
    });

    test('a multipolygon counts each of its parts', () {
      final area = GeoArea.fromGeoJson({
        'type': 'MultiPolygon',
        'coordinates': [
          [
            [
              [0, 0],
              [1, 0],
              [1, 1],
              [0, 0],
            ],
          ],
          [
            [
              [20, 20],
              [21, 20],
              [21, 21],
              [20, 21],
              [20, 20],
            ],
          ],
        ],
      })!;
      // GeoJSON positions are longitude, latitude.
      expect(area.contains(0.2, 0.8), isTrue);
      expect(area.contains(20.5, 20.5), isTrue);
      expect(area.contains(10, 10), isFalse);
    });

    test('reads JSON text, and rejects anything that is not an area', () {
      expect(
        GeoArea.fromGeoJson('{"type":"Polygon","coordinates":[[[0,0],[2,0],[2,2],[0,2],[0,0]]]}')
            ?.contains(1, 1),
        isTrue,
      );
      expect(GeoArea.fromGeoJson('not json'), isNull);
      expect(
        GeoArea.fromGeoJson({
          'type': 'Point',
          'coordinates': <num>[1, 2],
        }),
        isNull,
      );
      expect(GeoArea.fromGeoJson({'type': 'Polygon', 'coordinates': <Object>[]}), isNull);
      expect(GeoArea.fromGeoJson(null), isNull);
    });

    test("Norfolk's boundary holds Norwich and King's Lynn, not London or Cambridge", () {
      final place = (fixtureBody('inat/place_area_30379.json')['results'] as List).single as Map;
      final norfolk = GeoArea.fromGeoJson(place['geometry_geojson'])!;
      expect(norfolk.contains(52.6309, 1.2974), isTrue);
      expect(norfolk.contains(52.7517, 0.3958), isTrue);
      expect(norfolk.contains(51.5072, -0.1276), isFalse);
      expect(norfolk.contains(52.2053, 0.1218), isFalse);
    });
  });
}
