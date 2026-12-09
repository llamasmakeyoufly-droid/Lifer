/// The kingdoms Lifer colours and counts separately.
///
/// Names follow iNaturalist, the reference taxonomy. Anything else (such as
/// viruses) falls under [other].
enum Kingdom {
  animals('Animalia', 1, 'Animals'),
  plants('Plantae', 47126, 'Plants'),
  fungi('Fungi', 47170, 'Fungi'),
  chromista('Chromista', 48222, 'Chromista'),
  protozoa('Protozoa', 47686, 'Protozoa'),
  bacteria('Bacteria', 67333, 'Bacteria'),
  archaea('Archaea', 151817, 'Archaea'),
  other('', 0, 'Other');

  new(this.scientificName, this.inatId, this.label);

  /// The kingdom's scientific name in iNaturalist.
  final String scientificName;

  /// The kingdom's iNaturalist taxon ID (0 for [other]).
  final int inatId;

  /// English label, for example "Animals".
  final String label;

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
