// Records real API responses as test fixtures.
//
//   dart run tool/record_fixtures.dart          records fixtures not yet on disk
//   dart run tool/record_fixtures.dart --all    records them all again
//
// Recording again picks up today's data, which can change what tests expect.
//
// Reads the API contact from config/contact.json (git-ignored) and goes
// through Lifer's own HTTP client, so it identifies itself and keeps to the
// same rate limits as the app.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:lifer/core/config.dart';
import 'package:lifer/core/http/http_client.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';

const _inat = 'https://api.inaturalist.org/v1';
const _inat2 = 'https://api.inaturalist.org/v2';
const _names = 'locale=en&preferred_place_id=6857';
const _colXr = '7ddf754f-d193-4cc9-b351-99906754a03b';

/// Life, its kingdoms, and Aves.
const _speciesCounts = [48460, 1, 47126, 47170, 47686, 48222, 67333, 131236, 151817, 3];

/// The dragonflies and damselflies of Norfolk: a small checklist.
const _norfolkDragonflies = 'place_id=30379&taxon_id=47792&verifiable=true&quality_grade=research';

/// The places of the observation nearest Norwich (inat/places_near_norwich.json).
const _aroundNorwich = '6857,6858,30379,59614,67952,80627,81490,96372,97391,108692,149139,201397';

/// Norfolk dragonflies whose default photo has no open licence
/// (inat/species_counts_30379_47792.json).
const _withoutOpenPhoto = '61536,93437,94041,94048,109650,130407,208111';

String _speciesCountUrl(int id) =>
    '$_inat/taxa?taxon_id=$id&rank=species&is_active=true&per_page=1&only_id=true';

final fixtures = <String, String>{
  'inat/autocomplete_wren.json': '$_inat/taxa/autocomplete?q=wren&per_page=20&$_names',
  'inat/autocomplete_blackbird.json': '$_inat/taxa/autocomplete?q=blackbird&per_page=20&$_names',
  'inat/taxon_12716.json': '$_inat/taxa/12716?$_names',
  'inat/taxa_wren_changes.json': '$_inat/taxa/145363,7547,1720028,1720021,1720022?$_names',
  'inat/children_48460.json': '$_inat/taxa?parent_id=48460&is_active=true&per_page=200&$_names',
  'inat/children_3.json': '$_inat/taxa?parent_id=3&is_active=true&per_page=200&$_names',
  'inat/children_1.json': '$_inat/taxa?parent_id=1&is_active=true&per_page=200&$_names',
  for (final id in _speciesCounts) 'inat/species_count_$id.json': _speciesCountUrl(id),
  'inat/too_many_ids.json':
      '$_inat/taxa/1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31',
  'inat/places_search_norfolk.json':
      '$_inat2/search?q=Norfolk&sources=places&per_page=10&fields=(place:${INatClient.placeFields})',
  'inat/places_near_norwich.json':
      '$_inat2/observations?lat=52.63&lng=1.30&radius=1&per_page=1&fields=(place_ids:!t)',
  'inat/places_around_norwich.json':
      '$_inat2/places/$_aroundNorwich?fields=${INatClient.placeFields}',
  'inat/place_area_30379.json': '$_inat2/places/30379?fields=(id:!t,geometry_geojson:!t)',
  'inat/place_97391.json': '$_inat2/places/97391?fields=${INatClient.placeFields}',
  'inat/species_counts_30379_47792.json':
      '$_inat2/observations/species_counts?$_norfolkDragonflies&per_page=500&$_names'
      '&fields=${INatClient.speciesCountFields}',
  'inat/species_total_30379_47792.json':
      '$_inat2/observations/species_counts?$_norfolkDragonflies&per_page=0&fields=(count:!t)',
  'inat/introduced_30379_47792.json':
      '$_inat2/observations/species_counts?$_norfolkDragonflies&introduced=true&per_page=500'
      '&fields=${INatClient.countFields}',
  'inat/month_12_30379_47792.json':
      '$_inat2/observations/species_counts?$_norfolkDragonflies&month=12&per_page=500'
      '&fields=${INatClient.countFields}',
  'inat/month_9_30379_47792.json':
      '$_inat2/observations/species_counts?$_norfolkDragonflies&month=9&per_page=500'
      '&fields=${INatClient.countFields}',
  'inat/families_47792.json':
      '$_inat2/taxa?taxon_id=47792&rank=family&is_active=true&per_page=200&$_names'
      '&fields=${INatClient.taxonFields}',
  'inat/photos_30379_47792.json':
      '$_inat2/taxa/$_withoutOpenPhoto?fields=${INatClient.photoFields}',
  'inat/histogram_55625_30379.json':
      '$_inat/observations/histogram?taxon_id=55625&place_id=30379&verifiable=true'
      '&quality_grade=research&interval=month_of_year&date_field=observed',
  'gbif/match_turdus_merula.json':
      'https://api.gbif.org/v2/species/match?checklistKey=$_colXr&scientificName=Turdus%20merula&kingdom=Animalia&taxonRank=SPECIES',
  'inat/histogram_12716_6857.json':
      '$_inat/observations/histogram?taxon_id=12716&place_id=6857&verifiable=true'
      '&quality_grade=research&interval=month_of_year&date_field=observed',
  'gbif/map_7CYVX.json':
      'https://api.gbif.org/v2/map/occurrence/density/capabilities.json?checklistKey=$_colXr&taxonKey=7CYVX',
};

Future<void> main(List<String> args) async {
  final all = args.contains('--all');
  final contactFile = File('config/contact.json');
  final contact = contactFile.existsSync()
      ? (jsonDecode(contactFile.readAsStringSync()) as Map<String, dynamic>)['LIFER_CONTACT']
            as String
      : '';
  final dio = createHttpClient(
    userAgent: AppConfig.userAgent('fixture-recorder', contact: contact),
    maxRetries: 1,
  );
  const encoder = JsonEncoder.withIndent(' ');
  for (final MapEntry(key: path, value: url) in fixtures.entries) {
    if (!all && File('test/fixtures/$path').existsSync()) continue;
    final response = await dio.get<dynamic>(url, options: _acceptAnyStatus);
    final file = File('test/fixtures/$path')..createSync(recursive: true);
    final body = {'request': url, 'status': response.statusCode, 'body': response.data};
    file.writeAsStringSync('${encoder.convert(body)}\n');
    print('${response.statusCode} $path (${file.lengthSync()} bytes)');
  }
  dio.close();
}

final _acceptAnyStatus = Options(validateStatus: (_) => true);
