import 'package:lifer/domain/kingdom.dart';

/// The everyday groups Lifer shows, after iNaturalist's "iconic taxa".
enum LifeGroup {
  birds('Aves', 3, 'Birds', Kingdom.animals),
  mammals('Mammalia', 40151, 'Mammals', Kingdom.animals),
  reptiles('Reptilia', 26036, 'Reptiles', Kingdom.animals),
  amphibians('Amphibia', 20978, 'Amphibians', Kingdom.animals),
  fish('Actinopterygii', 47178, 'Fish', Kingdom.animals),
  insects('Insecta', 47158, 'Insects', Kingdom.animals),
  arachnids('Arachnida', 47119, 'Arachnids', Kingdom.animals),
  molluscs('Mollusca', 47115, 'Molluscs', Kingdom.animals),
  otherAnimals('Animalia', 1, 'Other animals', Kingdom.animals),
  plants('Plantae', 47126, 'Plants', Kingdom.plants),
  fungi('Fungi', 47170, 'Fungi', Kingdom.fungi),
  chromista('Chromista', 48222, 'Kelp and diatoms', Kingdom.chromista),
  protozoa('Protozoa', 47686, 'Protozoa', Kingdom.protozoa),
  other('', 48460, 'Other life', Kingdom.other);

  new(this.iconicName, this.inatId, this.label, this.kingdom);

  /// iNaturalist's `iconic_taxon_name`.
  final String iconicName;

  /// The iNaturalist taxon ID of the group's iconic taxon; Life for [other].
  final int inatId;

  /// The Lifer taxon ID of the group, to open it in the tree.
  String get taxonId => 'inat:$inatId';

  /// Plural English label, for example "Birds".
  final String label;
  final Kingdom kingdom;

  static LifeGroup of(String? iconicName) => LifeGroup.values.firstWhere(
    (g) => g != LifeGroup.other && g.iconicName == iconicName,
    orElse: () => LifeGroup.other,
  );
}
