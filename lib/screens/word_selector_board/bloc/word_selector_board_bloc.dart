import 'dart:math';
import 'dart:ui';
import 'package:rxdart/rxdart.dart';

class WordSelectorBoardBloc {
  double radius = 150;

  // Streams
  final BehaviorSubject<List<String>> _charsStream = BehaviorSubject.seeded([]);
  final BehaviorSubject<List<int>> _selectedIndexes = BehaviorSubject.seeded(
    [],
  );
  final BehaviorSubject<Offset?> _dragPosition = BehaviorSubject.seeded(null);
  final BehaviorSubject<String> _currentWord = BehaviorSubject.seeded("");

  // Getters
  Stream<List<String>> get chars => _charsStream.stream;
  Stream<List<int>> get selectedIndexes$ => _selectedIndexes.stream;
  Stream<Offset?> get dragPosition$ => _dragPosition.stream;
  Stream<String> get currentWord$ => _currentWord.stream;

  void init(List<String> chars) {
    _charsStream.add(chars);
  }

  // Shuffle letters
  void shuffle() {
    final chars = _charsStream.value;
    chars.shuffle();
    _charsStream.add(List.from(chars));
    _resetSelection();
  }

  // Start drag
  void startDrag(Offset pos) {
    _selectedIndexes.add([]);
    _updateSelection(pos);
  }

  // Update drag
  void updateDrag(Offset pos) {
    _dragPosition.add(pos);
    _updateSelection(pos);
  }

  // End drag → word is completed
  void endDrag() {
    final word = _selectedIndexes.value
        .map((i) => _charsStream.value[i])
        .join();
    if (word.isNotEmpty) {
      _currentWord.add(word);
    }
    _resetSelection();
  }

  void _resetSelection() {
    _dragPosition.add(null);
    _selectedIndexes.add([]);
  }

  // Check if drag is near a letter
  void _updateSelection(Offset pos) {
    final center = Offset(radius + 50, radius + 50);
    for (int i = 0; i < _charsStream.value.length; i++) {
      final angle = (2 * pi / _charsStream.value.length) * i;
      final letterPos = Offset(
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );
      if ((pos - letterPos).distance < 40) {
        if (!_selectedIndexes.value.contains(i)) {
          final updated = [..._selectedIndexes.value, i];
          _selectedIndexes.add(updated);
        }
      }
    }
  }

  void dispose() {
    _charsStream.close();
    _selectedIndexes.close();
    _dragPosition.close();
    _currentWord.close();
  }
}
