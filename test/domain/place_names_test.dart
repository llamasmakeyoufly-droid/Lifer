import 'package:flutter_test/flutter_test.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/domain/credits.dart';
import 'package:lifer/domain/place_names.dart';

void main() {
  test('places that take "the" get it in a sentence', () {
    expect(placeInSentence('Norfolk'), 'Norfolk');
    expect(placeInSentence('France'), 'France');
    expect(placeInSentence('United Kingdom'), 'the United Kingdom');
    expect(placeInSentence('United States'), 'the United States');
    expect(placeInSentence('Netherlands'), 'the Netherlands');
    expect(placeInSentence('Faroe Islands'), 'the Faroe Islands');
    expect(placeInSentence('Czech Republic'), 'the Czech Republic');
  });

  test('"in" a place and "native to" a place read the same way', () {
    expect(Format.inPlace('Norfolk'), 'in Norfolk');
    expect(Format.inPlace('United Kingdom'), 'in the United Kingdom');
    expect(Credits.establishment('native', 'Netherlands'), 'Native to the Netherlands');
    expect(Credits.establishment('introduced', 'Norfolk'), 'Introduced to Norfolk');
  });
}
