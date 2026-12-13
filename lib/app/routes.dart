/// Locations in the app, built in one place so links stay consistent.
abstract final class Routes {
  static const home = '/';
  static const tree = '/tree';
  static const lists = '/lists';
  static const profile = '/profile';
  static const credits = '/profile/credits';
  static const updates = '/updates';

  /// Search, then log what you pick.
  static const add = '/add';

  /// Search, then open the species page.
  static const search = '/add?mode=browse';

  /// Search, then return the choice to the screen that asked.
  static const pick = '/add?mode=pick';

  /// Choose a place and a group for a new checklist.
  static const newChecklist = '/lists/new';

  static String checklist(String id) => '/lists/$id';

  /// A species or group. From a checklist, [placeId] is the checklist's
  /// place, which the page then describes the species in.
  static String taxon(String taxonId, {int? placeId}) =>
      _withQuery('/taxon/${Uri.encodeComponent(taxonId)}', {'place': ?placeId?.toString()});

  static String treeAt(String taxonId) => '/tree/${Uri.encodeComponent(taxonId)}';

  static String sighting(String id) => '/sighting/$id';

  static String editSighting(String id) => '/sighting/$id/edit';

  static String log({String? taxonId, String? unidentifiedName}) =>
      _withQuery('/add/log', {'taxon': ?taxonId, 'name': ?unidentifiedName});

  static String list({String? group}) => _withQuery('/list', {'group': ?group});

  static String _withQuery(String path, Map<String, String> query) =>
      Uri(path: path, queryParameters: query.isEmpty ? null : query).toString();
}
