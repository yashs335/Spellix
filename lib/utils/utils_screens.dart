import 'package:flutter/material.dart';

class WordLayout extends StatelessWidget {
  final List<String> words = ["hard", "such", "way", "beat", "wil"];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        // width maybe screen width or fixed
        child: Column(
          // mainAxisSize: MainAxisSize.min,
          children: [
            // “hard” (4 letters), shifted right
            Padding(
              padding: EdgeInsets.only(left: 60), // shift right
              child: buildSlotRow("hard"),
            ),
            // “such” (4 letters), little less shift
            Padding(
              padding: EdgeInsets.only(left: 40),
              child: buildSlotRow("such"),
            ),
            // “way” (3 letters), center or shift
            Padding(
              padding: EdgeInsets.only(left: 80),
              child: buildSlotRow("way"),
            ),
            // “beat” (4 letters), align somewhat with “such”
            Padding(
              padding: EdgeInsets.only(left: 40),
              child: buildSlotRow("beat"),
            ),
            // “wil” (3 letters), under “way”
            Padding(
              padding: EdgeInsets.only(left: 80),
              child: buildSlotRow("wil"),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSlotRow(String word) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(word.length, (index) {
        return Container(
          width: 40,
          height: 50,
          margin: EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Text(
              "", // blank initially
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }),
    );
  }
}
