import 'package:lifer/domain/kingdom.dart';

/// The everyday groups Lifer shows, after iNaturalist's "iconic taxa".
enum LifeGroup {
  birds('Aves', 'Birds', Kingdom.animals),
  mammals('Mammalia', 'Mammals', Kingdom.animals),
  reptiles('Reptilia', 'Reptiles', Kingdom.animals),
  amphibians('Amphibia', 'Amphibians', Kingdom.animals),
  fish('Actinopterygii', 'Fish', Kingdom.animals),
  insects('Insecta', 'Insects', Kingdom.animals),
  arachnids('Arachnida', 'Arachnids', Kingdom.animals),
  molluscs('Mollusca', 'Molluscs', Kingdom.animals),
  otherAnimals('Animalia', 'Other animals', Kingdom.animals),
  plants('Plantae', 'Plants', Kingdom.plants),
  fungi('Fungi', 'Fungi', Kingdom.fungi),
  chromista('Chromista', 'Kelp and diatoms', Kingdom.chromista),
  protozoa('Protozoa', 'Protozoa', Kingdom.protozoa),
  other('', 'Other life', Kingdom.other);

  new(this.iconicName, this.label, this.kingdom);

  /// iNaturalist's `iconic_taxon_name`.
  final String iconicName;

  /// Plural English label, for example "Birds".
  final String label;
  final Kingdom kingdom;

  static LifeGroup of(String? iconicName) => LifeGroup.values.firstWhere(
    (g) => g != LifeGroup.other && g.iconicName == iconicName,
    orElse: () => LifeGroup.other,
  );
}
