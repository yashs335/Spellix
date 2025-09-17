import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:spellix/game_board_bloc.dart';

class WordPuzzleScreen extends StatefulWidget {
  @override
  _WordPuzzleScreenState createState() => _WordPuzzleScreenState();
}

class _WordPuzzleScreenState extends State<WordPuzzleScreen> {
  final int gridSize = 10;
  final _bloc = GameBoardBloc();
  final List<List<String>> grid = [];

  @override
  void initState() {
    super.initState();

    final data = _bloc.createGridOptimized([
      "COMMUNICATION",
      "ACTION",
      "CATION",
      "OMIT",
      "CANT",
      "COIN",
      "UNIT",
      "TUNIC",
      "TAINT",
      "CAM",
      "AINT",
      "MAC",
      "TION",
      "MUCH",
      "COMA",
    ], minSize: 30);
    grid.addAll(data);
    setState(() {});
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Word Puzzle Grid')),
      body: Column(
        children: [
          grid.isEmpty
              ? Center(child: Text("No words found"))
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    grid.length,
                    (i) => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        grid[i].length,
                        (j) => grid[i][j].isEmpty
                            ? SizedBox(height: 30, width: 30)
                            : Container(
                                height: 30,
                                width: 30,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: Colors.black),
                                ),
                                child: Center(
                                  child: Text(
                                    grid[i][j],
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
