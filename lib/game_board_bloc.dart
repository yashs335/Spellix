import 'package:rxdart/rxdart.dart';
import 'package:spellix/puzzle_model.dart';
import 'dart:math';

class GameBoardBloc {
  PuzzleModel puzzle = PuzzleModel(
    words: ["ART", "RAT", "TAR"],
    characters: ["A", "R", "T"],
    solution: [
      ["A", "R", "T", ""],
      ["", "A", "", ""],
      ["", "T", "A", "R"],
    ],
  );

  final BehaviorSubject<List<List<int>>> _gameData = BehaviorSubject.seeded([]);
  BehaviorSubject<List<List<int>>> get gameData => _gameData;

  final completeWord = BehaviorSubject<List<String>>.seeded([]);
  BehaviorSubject<List<String>> get completeWordStream => completeWord;

  void checkWordMatch(String word) {
    print("CHECKING WORD: $word");
    if (puzzle.words.contains(word)) {
      completeWord.add([...completeWord.value, word]);
      putCharacters(word);
    }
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
    print("First: $firstCharacterIndex");
    print("Last: $lastCharacterIndex");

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
      print("WORD CREATED vertical : $word");
    } else {
      for (int j = startPosition[1]; j <= endPosition[1]; j++) {
        final char = puzzle.solution[startPosition[0]][j];
        if (char.isNotEmpty) {
          word += char;
        }
        wordPositions.add([startPosition[0], j]);
      }
      print("WORD CREATED horizontal : $word");
    }

    if (word == expectedWord) {
      final data = [..._gameData.value];
      for (var pos in wordPositions) {
        if (!data.any((d) => d[0] == pos[0] && d[1] == pos[1])) {
          data.add(pos);
        }
      }
      print("ADDING TO DATA: $word");
      _gameData.add(data);
    } else {
      print("IGNORED (not a match): $word");
    }
  }

  List<List<String>> createGridOptimized(
    List<String> words, {
    int minSize = 20,
  }) {
    if (words.isEmpty) return [];

    // auto-calc a safe grid size
    final int longest = words.map((w) => w.length).reduce(max);
    final int totalChars = words.fold(0, (p, w) => p + w.length);
    int size = max(minSize, longest * 2);
    size = max(size, (sqrt(totalChars) * 3).ceil());

    // grid of letters and occupancy map (each cell stores a set like {'H','V'})
    List<List<String>> grid = List.generate(size, (_) => List.filled(size, ""));
    List<List<Set<String>>> occ = List.generate(
      size,
      (_) => List.generate(size, (_) => <String>{}),
    );

    int mid = size ~/ 2;
    List<Map<String, dynamic>> placed = [];

    // place the first word horizontally centered
    final String first = words[0].toUpperCase();
    for (int i = 0; i < first.length; i++) {
      grid[mid][mid + i] = first[i];
      occ[mid][mid + i].add('H');
    }
    placed.add({"word": first, "x": mid, "y": mid, "dir": "H"});

    // helper: strict placement rules
    bool canPlaceStrict(
      List<List<String>> g,
      List<List<Set<String>>> o,
      String word,
      int x,
      int y,
      String dir,
    ) {
      final int rows = g.length;
      final int cols = g[0].length;
      final int L = word.length;

      if (dir == 'H') {
        if (y < 0 || y + L > cols) return false;
        // cell before and after must be empty (to avoid accidental concatenation)
        if (y - 1 >= 0 && g[x][y - 1] != "") return false;
        if (y + L < cols && g[x][y + L] != "") return false;

        for (int i = 0; i < L; i++) {
          int nx = x;
          int ny = y + i;
          final ch = word[i];
          if (g[nx][ny] != "" && g[nx][ny] != ch) return false;
          // do not allow an existing horizontal word to occupy this cell
          if (o[nx][ny].contains('H')) return false;
          // neighbors above/below must be empty or must be part of a vertical word (crossing)
          if (nx - 1 >= 0 &&
              g[nx - 1][ny] != "" &&
              !o[nx - 1][ny].contains('V'))
            return false;
          if (nx + 1 < rows &&
              g[nx + 1][ny] != "" &&
              !o[nx + 1][ny].contains('V'))
            return false;
        }
        return true;
      } else {
        // vertical
        if (x < 0 || x + L > rows) return false;
        if (x - 1 >= 0 && g[x - 1][y] != "") return false;
        if (x + L < rows && g[x + L][y] != "") return false;

        for (int i = 0; i < L; i++) {
          int nx = x + i;
          int ny = y;
          final ch = word[i];
          if (g[nx][ny] != "" && g[nx][ny] != ch) return false;
          if (o[nx][ny].contains('V')) return false;
          // neighbors left/right must be empty or must be part of a horizontal word (crossing)
          if (ny - 1 >= 0 &&
              g[nx][ny - 1] != "" &&
              !o[nx][ny - 1].contains('H'))
            return false;
          if (ny + 1 < cols &&
              g[nx][ny + 1] != "" &&
              !o[nx][ny + 1].contains('H'))
            return false;
        }
        return true;
      }
    }

    // helper: place a word and mark occupancy
    void placeWordUpdate(
      List<List<String>> g,
      List<List<Set<String>>> o,
      String word,
      int x,
      int y,
      String dir,
    ) {
      if (dir == 'H') {
        for (int i = 0; i < word.length; i++) {
          g[x][y + i] = word[i];
          o[x][y + i].add('H');
        }
      } else {
        for (int i = 0; i < word.length; i++) {
          g[x + i][y] = word[i];
          o[x + i][y].add('V');
        }
      }
    }

    // try to place remaining words: search whole grid, prefer positions with more crossings
    for (int idx = 1; idx < words.length; idx++) {
      String word = words[idx].toUpperCase();
      int bestCross = -1;
      int? bestX, bestY;
      String? bestDir;

      for (int x = 0; x < size; x++) {
        for (int y = 0; y < size; y++) {
          if (canPlaceStrict(grid, occ, word, x, y, 'H')) {
            int cross = 0;
            for (int i = 0; i < word.length; i++) {
              if (grid[x][y + i] == word[i]) cross++;
            }
            if (cross > bestCross) {
              bestCross = cross;
              bestX = x;
              bestY = y;
              bestDir = 'H';
            }
          }
          if (canPlaceStrict(grid, occ, word, x, y, 'V')) {
            int cross = 0;
            for (int i = 0; i < word.length; i++) {
              if (grid[x + i][y] == word[i]) cross++;
            }
            if (cross > bestCross) {
              bestCross = cross;
              bestX = x;
              bestY = y;
              bestDir = 'V';
            }
          }
        }
      }

      if (bestX != null && bestY != null && bestDir != null) {
        placeWordUpdate(grid, occ, word, bestX, bestY, bestDir);
        placed.add({"word": word, "x": bestX, "y": bestY, "dir": bestDir});
      } else {
        // couldn't place this word with strict rules
        // (you can relax rules here or increase grid size and retry)
        // For now we just skip the word and continue
        // print -> debug
        // print('Could not place: $word');
      }
    }

    return _trimGrid(grid);
  }

  List<List<String>> _trimGrid(List<List<String>> grid) {
    int rows = grid.length;
    int cols = grid[0].length;
    int top = rows, bottom = -1, left = cols, right = -1;

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < cols; j++) {
        if (grid[i][j] != "") {
          if (i < top) top = i;
          if (i > bottom) bottom = i;
          if (j < left) left = j;
          if (j > right) right = j;
        }
      }
    }

    if (bottom == -1) return [[]]; // nothing placed

    List<List<String>> out = [];
    for (int i = top; i <= bottom; i++) {
      out.add(grid[i].sublist(left, right + 1));
    }
    return out;
  }
}
