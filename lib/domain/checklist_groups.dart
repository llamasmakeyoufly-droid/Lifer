import 'package:lifer/domain/kingdom.dart';
import 'package:lifer/domain/life_group.dart';
import 'package:meta/meta.dart';

/// What a checklist covers: an iNaturalist taxon, optionally leaving out
/// part of it (moths are the Lepidoptera without the butterflies).
@immutable
class ChecklistGroup {
  const new({
    required this.label,
    required this.taxonId,
    required this.lifeGroup,
    this.withoutTaxonId,
  });

  /// Plural, as in "Moths of Norfolk".
  final String label;

  /// iNaturalist taxon ID.
  final int taxonId;
  final int? withoutTaxonId;

  /// For the group's icon and colour.
  final LifeGroup lifeGroup;

  @override
  bool operator ==(Object other) =>
      other is ChecklistGroup &&
      other.taxonId == taxonId &&
      other.withoutTaxonId == withoutTaxonId &&
      other.label == label;

  @override
  int get hashCode => Object.hash(taxonId, withoutTaxonId, label);
}

/// The groups offered when making a checklist, by kingdom.
abstract final class ChecklistGroups {
  static const birds = ChecklistGroup(label: 'Birds', taxonId: 3, lifeGroup: LifeGroup.birds);
  static const mammals = ChecklistGroup(
    label: 'Mammals',
    taxonId: 40151,
    lifeGroup: LifeGroup.mammals,
  );
  static const reptiles = ChecklistGroup(
    label: 'Reptiles',
    taxonId: 26036,
    lifeGroup: LifeGroup.reptiles,
  );
  static const amphibians = ChecklistGroup(
    label: 'Amphibians',
    taxonId: 20978,
    lifeGroup: LifeGroup.amphibians,
  );
  static const fish = ChecklistGroup(
    label: 'Ray-finned fish',
    taxonId: 47178,
    lifeGroup: LifeGroup.fish,
  );
  static const butterflies = ChecklistGroup(
    label: 'Butterflies',
    taxonId: 47224,
    lifeGroup: LifeGroup.insects,
  );
  static const moths = ChecklistGroup(
    label: 'Moths',
    taxonId: 47157,
    withoutTaxonId: 47224,
    lifeGroup: LifeGroup.insects,
  );
  static const dragonflies = ChecklistGroup(
    label: 'Dragonflies and damselflies',
    taxonId: 47792,
    lifeGroup: LifeGroup.insects,
  );
  static const beetles = ChecklistGroup(
    label: 'Beetles',
    taxonId: 47208,
    lifeGroup: LifeGroup.insects,
  );
  static const ladybirds = ChecklistGroup(
    label: 'Ladybirds',
    taxonId: 48486,
    lifeGroup: LifeGroup.insects,
  );
  static const bees = ChecklistGroup(label: 'Bees', taxonId: 630955, lifeGroup: LifeGroup.insects);
  static const hoverflies = ChecklistGroup(
    label: 'Hoverflies',
    taxonId: 49995,
    lifeGroup: LifeGroup.insects,
  );
  static const grasshoppers = ChecklistGroup(
    label: 'Grasshoppers and crickets',
    taxonId: 47651,
    lifeGroup: LifeGroup.insects,
  );
  static const insects = ChecklistGroup(
    label: 'Insects',
    taxonId: 47158,
    lifeGroup: LifeGroup.insects,
  );
  static const spiders = ChecklistGroup(
    label: 'Spiders',
    taxonId: 47118,
    lifeGroup: LifeGroup.arachnids,
  );
  static const snails = ChecklistGroup(
    label: 'Snails and slugs',
    taxonId: 47114,
    lifeGroup: LifeGroup.molluscs,
  );

  static const plants = ChecklistGroup(
    label: 'Plants',
    taxonId: 47126,
    lifeGroup: LifeGroup.plants,
  );
  static const floweringPlants = ChecklistGroup(
    label: 'Flowering plants',
    taxonId: 47125,
    lifeGroup: LifeGroup.plants,
  );
  static const orchids = ChecklistGroup(
    label: 'Orchids',
    taxonId: 47217,
    lifeGroup: LifeGroup.plants,
  );
  static const ferns = ChecklistGroup(label: 'Ferns', taxonId: 121943, lifeGroup: LifeGroup.plants);
  static const conifers = ChecklistGroup(
    label: 'Conifers',
    taxonId: 136329,
    lifeGroup: LifeGroup.plants,
  );
  static const mosses = ChecklistGroup(
    label: 'Mosses',
    taxonId: 311249,
    lifeGroup: LifeGroup.plants,
  );

  static const fungi = ChecklistGroup(
    label: 'Fungi and lichens',
    taxonId: 47170,
    lifeGroup: LifeGroup.fungi,
  );
  static const mushrooms = ChecklistGroup(
    label: 'Mushrooms and brackets',
    taxonId: 50814,
    lifeGroup: LifeGroup.fungi,
  );
  static const lichens = ChecklistGroup(
    label: 'Lichens',
    taxonId: 54743,
    lifeGroup: LifeGroup.fungi,
  );

  /// The presets, by kingdom, commonest choices first.
  static const byKingdom = <(Kingdom, List<ChecklistGroup>)>[
    (
      Kingdom.animals,
      [
        birds,
        mammals,
        butterflies,
        moths,
        dragonflies,
        reptiles,
        amphibians,
        fish,
        beetles,
        ladybirds,
        bees,
        hoverflies,
        grasshoppers,
        insects,
        spiders,
        snails,
      ],
    ),
    (Kingdom.plants, [plants, floweringPlants, orchids, ferns, conifers, mosses]),
    (Kingdom.fungi, [fungi, mushrooms, lichens]),
  ];

  /// The preset for an iNaturalist taxon, if there is one.
  static ChecklistGroup? forTaxon(int taxonId, {int? withoutTaxonId}) {
    for (final (_, groups) in byKingdom) {
      for (final group in groups) {
        if (group.taxonId == taxonId && group.withoutTaxonId == withoutTaxonId) return group;
      }
    }
    return null;
  }
}
