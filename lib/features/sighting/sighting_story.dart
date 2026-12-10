import 'package:intl/intl.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/kingdom.dart';
import 'package:lifer/domain/life_group.dart';

/// A sighting told the way you'd write it in a notebook:
/// "Two birds heard at Garden this morning."
///
/// It says how many, of what, how you knew, where and when, so the page
/// doesn't need a row for each. Times near [now] read as "this morning" or
/// "yesterday evening"; older ones as "on Monday afternoon, 7 December".
String sightingStory(SightingRow sighting, {required LifeGroup group, required DateTime now}) {
  final count = sighting.individualCount;
  final adjective = sighting.isWild
      ? null
      : group.kingdom == Kingdom.animals
      ? 'captive'
      : 'cultivated';
  // One is what the form starts at, so it goes unsaid: only a number of
  // them is worth telling.
  final described = switch ((count, _nouns[group])) {
    (final n?, final noun?) when n > 1 => (n, adjective, noun),
    _ => null,
  };

  final String subject;
  final String verb;
  switch (sighting.evidenceKind) {
    case Evidence.sign:
      subject = described == null ? 'Signs' : 'Signs of ${_describe(described)}';
      verb = 'found';
    case final evidence:
      subject = switch ((described, count)) {
        (final described?, _) => _describe(described),
        (null, final n?) when n > 1 => _number(n),
        _ => '',
      };
      verb = switch (evidence) {
        Evidence.heard => 'heard',
        Evidence.other => 'recorded',
        Evidence.seen || Evidence.sign => 'seen',
      };
  }

  final parts = [
    if (subject.isEmpty) _capitalise(verb) else '$subject $verb',
    // Without a count there's no noun to call captive, so say it here.
    if (!sighting.isWild && described == null)
      switch (group.kingdom) {
        Kingdom.animals => 'in captivity',
        Kingdom.plants || Kingdom.fungi => 'in cultivation',
        _ => 'in captivity or cultivation',
      },
    if (sighting.placeLabel case final place?) 'at ${place.trim()}',
    _when(sighting.observedLocal, sighting.precision, now),
  ];
  return '${_capitalise(parts.join(' '))}.';
}

/// What to call several of a group, or nothing where there's no everyday
/// word.
const _nouns = <LifeGroup, String>{
  LifeGroup.birds: 'birds',
  LifeGroup.mammals: 'mammals',
  LifeGroup.reptiles: 'reptiles',
  LifeGroup.amphibians: 'amphibians',
  LifeGroup.fish: 'fish',
  LifeGroup.insects: 'insects',
  LifeGroup.arachnids: 'arachnids',
  LifeGroup.molluscs: 'molluscs',
  LifeGroup.otherAnimals: 'animals',
  LifeGroup.plants: 'plants',
  LifeGroup.fungi: 'fungi',
};

const _words = ['two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten'];

/// "two", "ten", "12", "1,400", for two or more.
String _number(int n) => n - 2 < _words.length ? _words[n - 2] : Format.count(n);

/// "two birds", "three captive mammals".
String _describe((int, String?, String) described) {
  final (n, adjective, noun) = described;
  return '${_number(n)} ${adjective == null ? noun : '$adjective $noun'}';
}

String _capitalise(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// "this morning", "yesterday", "on Monday afternoon, 7 December", "in
/// March 2024": as precisely as the date was recorded.
String _when(DateTime local, DatePrecision precision, DateTime now) {
  final sameYear = local.year == now.year;
  // Kept on one line: "1" alone at the end of a line reads as a count.
  final day = DateFormat(
    sameYear ? 'd MMMM' : 'd MMMM y',
    Format.locale,
  ).format(local).replaceAll(' ', '\u00A0');
  final weekday = DateFormat('EEEE', Format.locale).format(local);
  final daysAgo = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(local.year, local.month, local.day)).inDays;
  switch (precision) {
    case DatePrecision.year:
      return sameYear ? 'this year' : 'in ${local.year}';
    case DatePrecision.month:
      return 'in ${DateFormat(sameYear ? 'MMMM' : 'MMMM y', Format.locale).format(local)}';
    case DatePrecision.day:
      return switch (daysAgo) {
        0 => 'today',
        1 => 'yesterday',
        _ => 'on $weekday $day',
      };
    case DatePrecision.minute:
      final hour = local.hour;
      // Before five is the small hours: "early on Monday morning".
      final early = hour < 5;
      final part = switch (hour) {
        < 12 => 'morning',
        < 17 => 'afternoon',
        < 21 => 'evening',
        _ => 'night',
      };
      return switch (daysAgo) {
        0 when part == 'night' => 'tonight',
        0 => early ? 'early this morning' : 'this $part',
        1 when part == 'night' => 'last night',
        1 => early ? 'early yesterday morning' : 'yesterday $part',
        _ => '${early ? 'early ' : ''}on $weekday $part, $day',
      };
  }
}
