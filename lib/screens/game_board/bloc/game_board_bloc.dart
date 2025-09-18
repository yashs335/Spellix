import 'package:rxdart/rxdart.dart';
import 'package:spellix/screens/game_board/model/puzzle_model.dart';
import 'package:spellix/utils/puzzle.dart';

class GameBoardBloc {
  late PuzzleModel puzzle;

  GameBoardBloc(int level) {
    puzzle = Puzzle(level).puzzle;
  }

  final BehaviorSubject<List<List<int>>> _gameData = BehaviorSubject.seeded([]);
  BehaviorSubject<List<List<int>>> get gameData => _gameData;

  final completeWord = BehaviorSubject<List<String>>.seeded([]);
  BehaviorSubject<List<String>> get completeWordStream => completeWord;

  final BehaviorSubject<String> _word = BehaviorSubject.seeded("");
  BehaviorSubject<String> get word => _word;

  void addWord(String word) {
    _word.add(_word.value + word);
    checkWordMatch();
  }

  void checkWordMatch() {
    if (puzzle.words.contains(_word.value)) {
      completeWord.add([...completeWord.value, _word.value]);
      putCharacters(_word.value);
    }
    _word.add("");
  }

  void putCharacters(String word) {
    List<List<int>> firstCharacterIndex = [];
    List<List<int>> lastCharacterIndex = [];
    String firstCharacter = word[0];
    String lastCharacter = word[word.length - 1];

    for (int i = 0; i < puzzle.solution.length; i++) {
      for (int j = 0; j < puzzle.solution[i].length; j++) {
        if (puzzle.solution[i][j] == firstCharacter) {
          firstCharacterIndex.add([i, j]);
        }
        if (puzzle.solution[i][j] == lastCharacter) {
          lastCharacterIndex.add([i, j]);
        }
      }
    }
    // print("First: $firstCharacterIndex");
    // print("Last: $lastCharacterIndex");

    for (var start in firstCharacterIndex) {
      for (var end in lastCharacterIndex) {
        // horizontal
        if (start[0] == end[0] && start[1] < end[1]) {
          createWordFromSolution(
            startPosition: start,
            endPosition: end,
            expectedWord: word,
            isVertical: false,
          );
        }
        // vertical
        if (start[1] == end[1] && start[0] < end[0]) {
          createWordFromSolution(
            startPosition: start,
            endPosition: end,
            expectedWord: word,
            isVertical: true,
          );
        }
      }
    }
  }

  void createWordFromSolution({
    required List<int> startPosition,
    required List<int> endPosition,
    required String expectedWord,
    bool isVertical = false,
  }) {
    String word = "";
    List<List<int>> wordPositions = [];

    if (isVertical) {
      for (int i = startPosition[0]; i <= endPosition[0]; i++) {
        final char = puzzle.solution[i][startPosition[1]];
        if (char.isNotEmpty) {
          word += char;
        }
        wordPositions.add([i, startPosition[1]]);
      }
      // print("WORD CREATED vertical : $word");
    } else {
      for (int j = startPosition[1]; j <= endPosition[1]; j++) {
        final char = puzzle.solution[startPosition[0]][j];
        if (char.isNotEmpty) {
          word += char;
        }
        wordPositions.add([startPosition[0], j]);
      }
      // print("WORD CREATED horizontal : $word");
    }

    if (word == expectedWord) {
      final data = [..._gameData.value];
      for (var pos in wordPositions) {
        if (!data.any((d) => d[0] == pos[0] && d[1] == pos[1])) {
          data.add(pos);
        }
      }
      // print("ADDING TO DATA: $word");
      _gameData.add(data);
    }
  }
}
