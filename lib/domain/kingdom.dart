/// The kingdoms Lifer colours and counts separately.
///
/// Names follow iNaturalist, the reference taxonomy. Anything else (such as
/// viruses) falls under [other].
enum Kingdom {
  animals('Animalia', 1),
  plants('Plantae', 47126),
  fungi('Fungi', 47170),
  chromista('Chromista', 48222),
  protozoa('Protozoa', 47686),
  bacteria('Bacteria', 67333),
  archaea('Archaea', 151817),
  other('', 0);

  new(this.scientificName, this.inatId);

  /// The kingdom's scientific name in iNaturalist.
  final String scientificName;

  /// The kingdom's iNaturalist taxon ID (0 for [other]).
  final int inatId;

  /// The Lifer taxon ID, for example `inat:1` for animals.
  String get taxonId => 'inat:$inatId';

  static Kingdom fromScientificName(String? name) => Kingdom.values.firstWhere(
    (k) => k != Kingdom.other && k.scientificName == name,
    orElse: () => Kingdom.other,
  );

  static Kingdom fromTaxonId(String? id) => Kingdom.values.firstWhere(
    (k) => k != Kingdom.other && k.taxonId == id,
    orElse: () => Kingdom.other,
  );
}
