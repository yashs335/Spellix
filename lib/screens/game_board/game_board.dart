import 'package:flutter/material.dart';
import 'package:spellix/screens/splash_screen.dart';
import 'package:spellix/screens/word_selector_board/word_selector_board.dart';
import 'package:spellix/screens/game_board/bloc/game_board_bloc.dart';
import 'package:spellix/screens/game_board/model/puzzle_model.dart';

class GameBoard extends StatefulWidget {
  final int level;
  const GameBoard({super.key, required this.level});

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard> {
  late GameBoardBloc _bloc;

  @override
  void initState() {
    _bloc = GameBoardBloc(widget.level);
    _bloc.completeWordStream.listen((event) {
      if (event.length == _bloc.puzzle.words.length) {
        showWinMessage();
      }
    });
    super.initState();
  }

  void showWinMessage() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Congratulations!'),
          content: const Text('You have won the game!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => SplashScreen(level: widget.level - 1),
                ),
              ),
              child: const Text('Play again'),
            ),
            TextButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => SplashScreen(level: widget.level),
                ),
              ),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    PuzzleModel puzzle = _bloc.puzzle;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double boxSize =
        (screenHeight * 0.09) - (puzzle.words.length.toDouble() * 10);

    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/background.jpeg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Center(
              child: InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CustomPaint()),
                ),
                child: Text(
                  "Spelix",
                  style: TextStyle(
                    color: Color(0xff0F1A29).withValues(alpha: 0.8),
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
        body: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 20),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  puzzle.solution.length,
                  (i) => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      puzzle.solution[i].length,
                      (j) => puzzle.solution[i][j].isEmpty
                          ? SizedBox(height: boxSize, width: boxSize)
                          : Container(
                              height: boxSize,
                              width: boxSize,
                              margin: EdgeInsets.all(1.5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                border: Border.all(
                                  color: Colors.blueGrey.withValues(alpha: 0.5),
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: StreamBuilder(
                                  stream: _bloc.gameData,
                                  builder: (context, snapshot) {
                                    List<List<int>> gameData =
                                        snapshot.data ?? [];
                                    bool isVisible = false;
                                    for (var pos in gameData) {
                                      if (pos[0] == i && pos[1] == j) {
                                        isVisible = true;
                                        break;
                                      }
                                    }
                                    return Text(
                                      isVisible ? puzzle.solution[i][j] : "",
                                      style: TextStyle(
                                        fontSize:
                                            30 - puzzle.words.length.toDouble(),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              Spacer(),

              SizedBox(height: 20),
              WordSelectorBoard(
                radius:
                    (screenWidth * 0.3) - (puzzle.words.length.toDouble() * 10),
                initialChars: puzzle.characters,
                callback: (word) {
                  print(word);
                  _bloc.addWord(word);
                },
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
