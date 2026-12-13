/// A place's name as it reads in a sentence: "the United Kingdom",
/// "the Netherlands", but "Norfolk".
String placeInSentence(String name) => _takesThe(name) ? 'the $name' : name;

bool _takesThe(String name) =>
    name.startsWith('United ') ||
    name.startsWith('Republic ') ||
    name.endsWith(' Islands') ||
    name.endsWith(' Republic') ||
    const {
      'Bahamas',
      'Comoros',
      'Gambia',
      'Maldives',
      'Netherlands',
      'Philippines',
      'Seychelles',
    }.contains(name);
