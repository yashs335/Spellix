class PuzzleModel {
  final List<String> words;
  final List<String> characters;
  final List<List<String>> solution;

  PuzzleModel({
    required this.words,
    required this.characters,
    required this.solution,
  });

  factory PuzzleModel.fromJson(Map<String, dynamic> json) {
    return PuzzleModel(
      words: List<String>.from(json['words'] ?? []),
      characters: List<String>.from(json['characters'] ?? []),
      solution:
          (json['solution'] as List<dynamic>?)
              ?.map((row) => List<String>.from(row))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {"words": words, "characters": characters, "solution": solution};
  }
}

class PuzzleLevelModel {
  final Map<String, PuzzleModel> levels;

  PuzzleLevelModel({required this.levels});

  factory PuzzleLevelModel.fromJson(Map<String, dynamic> json) {
    final levels = <String, PuzzleModel>{};
    json.forEach((key, value) {
      levels[key] = PuzzleModel.fromJson(Map<String, dynamic>.from(value));
    });
    return PuzzleLevelModel(levels: levels);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    levels.forEach((key, value) {
      data[key] = value.toJson();
    });
    return data;
  }
}
