/// Whether [name] says one of [words], in either language.
///
/// A catalogue is written in the app's own language, so a name has to be
/// understood in both. Arabic writes the article on the word («البرجر»), so
/// an Arabic word is looked for inside the name. A Latin word has to be a
/// whole word of it: «Chocolate Cake» carries «cola» inside «chocolate», and
/// a cake is not a drink.
bool saysWord(String name, List<String> words) {
  final lowered = name.toLowerCase();
  final tokens = lowered.split(_latinSplit).toSet();
  return words.any((w) => _arabicLetter.hasMatch(w)
      ? lowered.contains(w)
      : tokens.contains(w));
}

final _arabicLetter = RegExp(r'[\u0600-\u06FF]');
final _latinSplit = RegExp(r'[^a-z0-9]+');
