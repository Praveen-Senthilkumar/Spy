import 'package:equatable/equatable.dart';
import '../models/player.dart';
import '../models/game_word.dart';
import '../models/player_config.dart';

abstract class GameState extends Equatable {
  final PlayerConfig config;
  final GameWord? currentWord;
  final List<Player> players;
  final int currentPlayerIndex;
  final bool isLoading;
  final String? errorMessage;

  const GameState({
    required this.config,
    this.currentWord,
    required this.players,
    this.currentPlayerIndex = 0,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [
    config,
    currentWord,
    players,
    currentPlayerIndex,
    isLoading,
    errorMessage
  ];
}

class GameInitial extends GameState {
  const GameInitial({
    required super.config,
    super.currentWord,
    super.players = const [],
  });
}

class GameLoading extends GameState {
  const GameLoading({
    required super.config,
    super.currentWord,
    required super.players,
  }) : super(isLoading: true);
}

class GameError extends GameState {
  const GameError({
    required super.config,
    super.currentWord,
    required super.players,
    required String errorMessage,
  }) : super(errorMessage: errorMessage);
}

class GameWordLoaded extends GameState {
  const GameWordLoaded({
    required super.config,
    required GameWord currentWord,
    required super.players,
  }) : super(currentWord: currentWord);
}

class PlayerAdded extends GameState {
  const PlayerAdded({
    required super.config,
    required super.currentWord,
    required super.players,
    required super.currentPlayerIndex,
  });
}

class PlayerChoosingCard extends GameState {
  const PlayerChoosingCard({
    required super.config,
    required super.currentWord,
    required super.players,
    required super.currentPlayerIndex,
  });
}

class CardChosen extends GameState {
  const CardChosen({
    required super.config,
    required super.currentWord,
    required super.players,
    required super.currentPlayerIndex,
  });
}

class AllPlayersReady extends GameState {
  const AllPlayersReady({
    required super.config,
    required super.currentWord,
    required super.players,
  });
}

class VotingStarted extends GameState {
  const VotingStarted({
    required super.config,
    required super.currentWord,
    required super.players,
  });
}

class VoteSubmitted extends GameState {
  const VoteSubmitted({
    required super.config,
    required super.currentWord,
    required super.players,
  });
}

class GameCompleted extends GameState {
  final Player? winner;

  const GameCompleted({
    required super.config,
    required super.currentWord,
    required super.players,
    required this.winner,
  });

  @override
  List<Object?> get props => [...super.props, winner];
}