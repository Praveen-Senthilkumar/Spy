class Player {
  final String id;
  String name;
  final bool isUndercover;
  final String word;
  bool hasChosenCard;
  bool isEliminated;
  int votesReceived;

  Player({
    required this.id,
    required this.name,
    required this.isUndercover,
    required this.word,
    this.hasChosenCard = false,
    this.isEliminated = false,
    this.votesReceived = 0,
  });

  Player copyWith({
    String? name,
    bool? hasChosenCard,
    bool? isEliminated,
    int? votesReceived,
  }) {
    return Player(
      id: id,
      name: name ?? this.name,
      isUndercover: isUndercover,
      word: word,
      hasChosenCard: hasChosenCard ?? this.hasChosenCard,
      isEliminated: isEliminated ?? this.isEliminated,
      votesReceived: votesReceived ?? this.votesReceived,
    );
  }
}