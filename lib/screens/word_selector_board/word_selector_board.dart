import 'dart:math';
import 'package:flutter/material.dart';
import 'package:spellix/screens/word_selector_board/bloc/word_selector_board_bloc.dart';
import 'package:spellix/screens/word_selector_board/paint/liner_painter.dart';

class WordSelectorBoard extends StatefulWidget {
  final List<String> initialChars;
  final Function(String) callback;
  final double? radius;

  const WordSelectorBoard({
    super.key,
    required this.initialChars,
    required this.callback,
    this.radius,
  });

  @override
  State<WordSelectorBoard> createState() => _WordSelectorBoardState();
}

class _WordSelectorBoardState extends State<WordSelectorBoard> {
  final WordSelectorBoardBloc bloc = WordSelectorBoardBloc();

  @override
  void initState() {
    super.initState();
    if (widget.radius != null) {
      bloc.radius = widget.radius!;
    }
    bloc.init(widget.initialChars);
    bloc.currentWord$.listen((event) {
      widget.callback(event);
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = bloc.radius * 2 + 100;
    final center = Offset(bloc.radius + 50, bloc.radius + 50);

    return GestureDetector(
      onPanStart: (d) => bloc.startDrag(d.localPosition),
      onPanUpdate: (d) => bloc.updateDrag(d.localPosition),
      onPanEnd: (_) => bloc.endDrag(),
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 🔵 Outer circle
            CircleAvatar(
              radius: bloc.radius + 60,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
            ),

            // 🎨 Lines
            StreamBuilder<List<String>>(
              stream: bloc.chars,
              builder: (context, charsSnap) {
                return StreamBuilder<List<int>>(
                  stream: bloc.selectedIndexes$,
                  builder: (context, selSnap) {
                    return StreamBuilder<Offset?>(
                      stream: bloc.dragPosition$,
                      builder: (context, dragSnap) {
                        return CustomPaint(
                          size: Size(size, size),
                          painter: LinePainter(
                            charsSnap.data ?? [],
                            bloc.radius,
                            selSnap.data ?? [],
                            dragSnap.data,
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),

            // 🔄 Shuffle button
            CircleAvatar(
              radius: bloc.radius / 3,
              backgroundColor: Colors.white.withValues(alpha: 0.5),
              child: IconButton(
                icon: const Icon(
                  Icons.shuffle_rounded,
                  color: Color(0xff0F1A29),
                ),
                iconSize: bloc.radius / 2.5,
                onPressed: bloc.shuffle,
              ),
            ),

            // ⚪ Letters
            StreamBuilder<List<String>>(
              stream: bloc.chars,
              builder: (context, snapshot) {
                final chars = snapshot.data ?? [];
                return Stack(
                  children: List.generate(chars.length, (i) {
                    final angle = (2 * pi / chars.length) * i;
                    final x = bloc.radius * cos(angle);
                    final y = bloc.radius * sin(angle);

                    return Positioned(
                      left: center.dx + x - 30,
                      top: center.dy + y - 30,
                      child: StreamBuilder<List<int>>(
                        stream: bloc.selectedIndexes$,
                        builder: (context, selSnap) {
                          final selected = selSnap.data?.contains(i) ?? false;
                          return CircleAvatar(
                            radius: 30,
                            backgroundColor: selected
                                ? Colors.white54
                                : const Color(0xff0F1A29),
                            child: Text(
                              chars[i],
                              style: TextStyle(
                                color: selected
                                    ? const Color(0xff0F1A29)
                                    : Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
