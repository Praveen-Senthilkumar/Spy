class PlayerConfig {
  final int civilianPlayers;
  final int undercoverPlayers;

  const PlayerConfig({
    this.civilianPlayers = 5,
    this.undercoverPlayers = 1,
  });

  int get totalPlayers => civilianPlayers + undercoverPlayers;

  PlayerConfig copyWith({
    int? civilianPlayers,
    int? undercoverPlayers,
  }) {
    return PlayerConfig(
      civilianPlayers: civilianPlayers ?? this.civilianPlayers,
      undercoverPlayers: undercoverPlayers ?? this.undercoverPlayers,
    );
  }
}