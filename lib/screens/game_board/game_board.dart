import 'dart:math';
import 'package:flutter/material.dart';
import 'package:spellix/screens/game_board/bloc/game_board_bloc.dart';
import 'package:spellix/screens/game_board/model/puzzle_model.dart';
import 'package:spellix/utils/utils_screens.dart';

class GameBoard extends StatefulWidget {
  const GameBoard({super.key});

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard> {
  final TextEditingController controller = TextEditingController();
  final _bloc = GameBoardBloc();

  @override
  void initState() {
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
              onPressed: () => Navigator.pop(context),
              child: const Text('Play again'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spelix'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => WordLayout()),
            ),
          ),
        ],
      ),
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 50.0),
              child: TextField(controller: controller),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                puzzle.solution.length,
                (i) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    puzzle.solution[i].length,
                    (j) => puzzle.solution[i][j].isEmpty
                        ? SizedBox(
                            height: 50 - puzzle.words.length.toDouble(),
                            width: 50 - puzzle.words.length.toDouble(),
                          )
                        : Container(
                            height: 50 - puzzle.words.length.toDouble(),
                            width: 50 - puzzle.words.length.toDouble(),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              border: Border.all(color: Colors.black),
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
                                      fontSize: 30,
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
            _circleAvatarWithWidgets(150, puzzle.characters),
          ],
        ),
      ),
    );
  }

  Widget _circleAvatarWithWidgets(double radius, List<String> words) {
    return Container(
      color: Colors.amber,
      width: radius * 2 + 100,
      height: radius * 2 + 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircleAvatar(
            radius: radius + 50,
            backgroundColor: Colors.blueGrey,
            child: Text("A"),
          ),
          ...List.generate(words.length, (index) {
            double angle = (2 * pi / words.length) * index;
            double x = radius * cos(angle);
            double y = radius * sin(angle);
            return Positioned(
              left: radius + x + 20,
              top: radius + y + 20,
              child: InkWell(
                onTap: () {
                  controller.text = controller.text + words[index];
                  _bloc.checkWordMatch(controller.text);
                },
                onDoubleTap: () => controller.clear(),
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.red,
                  child: Text(
                    words[index],
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
