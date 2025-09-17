import 'dart:math';
import 'package:english_words/english_words.dart';

class WordGenerator {
  /// A private list containing all English words from the `english_words` package.
  final List<String> _allWords = all.toList();

  /// A random number generator used for selecting words.
  final Random _random = Random();

  /// Generates a single random English word.
  ///
  /// Throws a [StateError] if there are no words available to generate.
  String randomWord() {
    if (_allWords.isEmpty) {
      throw StateError('No words available to generate.');
    }
    print(_allWords.length);
    return _allWords[_random.nextInt(_allWords.length)];
  }

  /// Generates a list of [count] random English words.
  ///
  /// Words may be duplicated if [count] is greater than the number of unique
  /// words available or if they are randomly selected more than once.
  ///
  /// Throws an [ArgumentError] if [count] is negative.
  /// Throws a [StateError] if [count] is greater than 0 but no words are available.
  List<String> randomWords(int count) {
    if (count < 0) {
      throw ArgumentError.value(count, 'count', 'Count cannot be negative.');
    }
    if (count == 0) {
      return [];
    }
    if (_allWords.isEmpty) {
      throw StateError('No words available to generate.');
    }

    final List<String> result = <String>[];
    for (int i = 0; i < count; i++) {
      result.add(randomWord());
    }
    return result;
  }
}
