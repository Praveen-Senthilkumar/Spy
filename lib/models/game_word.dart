class GameWord {
  final String civilianWord;
  final String undercoverWord;

  const GameWord({
    required this.civilianWord,
    required this.undercoverWord,
  });

  factory GameWord.fromJson(Map<String, dynamic> json) {
    return GameWord(
      civilianWord: json['civilianWord'],
      undercoverWord: json['undercoverWord'],
    );
  }
}