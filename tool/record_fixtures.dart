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

const _inat = 'https://api.inaturalist.org/v1';
const _names = 'locale=en&preferred_place_id=6857';
const _colXr = '7ddf754f-d193-4cc9-b351-99906754a03b';

/// Life, its kingdoms, and Aves.
const _speciesCounts = [48460, 1, 47126, 47170, 47686, 48222, 67333, 131236, 151817, 3];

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
  'gbif/match_turdus_merula.json':
      'https://api.gbif.org/v2/species/match?checklistKey=$_colXr&scientificName=Turdus%20merula&kingdom=Animalia&taxonRank=SPECIES',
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
