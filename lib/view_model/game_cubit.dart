import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/player.dart';
import '../models/game_word.dart';
import '../models/player_config.dart';
import 'game_state.dart';

class GameCubit extends Cubit<GameState> {
  GameCubit() : super(GameInitial(config: const PlayerConfig()));

  final Random _random = Random();
  List<GameWord> _allWords = [];

  // Load words from JSON asset
  Future<void> loadWords() async {
    try {
      emit(GameLoading(
        config: state.config,
        players: state.players,
      ));

      final jsonString = await rootBundle.loadString('assets/data/word_data.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      jsonList.shuffle(_random);

      _allWords = jsonList.map((json) => GameWord.fromJson(json)).toList();

      if (_allWords.isEmpty) {
        throw Exception('No words found in data file');
      }

      emit(GameWordLoaded(
        config: state.config,
        currentWord: _allWords.first,
        players: state.players,
      ));
    } catch (e) {
      emit(GameError(
        config: state.config,
        players: state.players,
        errorMessage: 'Failed to load words: ${e.toString()}',
      ));
    }
  }

  // Start a new game with player configuration
  void startNewGame(PlayerConfig config) {
    if (_allWords.isEmpty) {
      emit(GameError(
        config: config,
        players: state.players,
        errorMessage: 'Words not loaded yet',
      ));
      return;
    }

    // Pick a random word set
    final randomWord = _allWords[_random.nextInt(_allWords.length)];

    emit(GameWordLoaded(
      config: config,
      currentWord: randomWord,
      players: [],
    ));
  }

  // Add a new player with name
  void addPlayer(String name) {
    if (state.currentWord == null) return;

    final currentPlayers = List<Player>.from(state.players);

    // Calculate if this player should be undercover
    final totalPlayers = currentPlayers.length + 1;
    final currentUndercoverCount = currentPlayers.where((p) => p.isUndercover).length;
    final shouldBeUndercover = _determineIfUndercover(
      totalPlayers,
      currentUndercoverCount,
      state.config.undercoverPlayers,
    );

    // Assign word based on role
    final word = shouldBeUndercover
        ? state.currentWord!.undercoverWord
        : state.currentWord!.civilianWord;

    final newPlayer = Player(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      isUndercover: shouldBeUndercover,
      word: word,
    );

    currentPlayers.add(newPlayer);

    emit(PlayerAdded(
      config: state.config,
      currentWord: state.currentWord!,
      players: currentPlayers,
      currentPlayerIndex: currentPlayers.length - 1,
    ));
  }

  // Helper to determine if new player should be undercover
  bool _determineIfUndercover(
      int totalPlayers,
      int currentUndercoverCount,
      int targetUndercoverCount,
      ) {
    if (currentUndercoverCount >= targetUndercoverCount) return false;

    final remainingSlots = targetUndercoverCount - currentUndercoverCount;
    final remainingPlayers = state.config.totalPlayers - totalPlayers + 1;

    // Simple probability calculation
    return _random.nextDouble() < (remainingSlots / remainingPlayers);
  }

  // Start card choosing for current player
  void startPlayerChoosing() {
    emit(PlayerChoosingCard(
      config: state.config,
      currentWord: state.currentWord!,
      players: state.players,
      currentPlayerIndex: state.currentPlayerIndex,
    ));
  }

  // Mark current player's card as chosen
  void markCardChosen() {
    final updatedPlayers = List<Player>.from(state.players);

    if (state.currentPlayerIndex < updatedPlayers.length) {
      final player = updatedPlayers[state.currentPlayerIndex];
      updatedPlayers[state.currentPlayerIndex] = player.copyWith(
        hasChosenCard: true,
      );
    }

    // Check if all players have chosen cards
    final allChosen = updatedPlayers.every((player) => player.hasChosenCard);

    if (allChosen && updatedPlayers.length == state.config.totalPlayers) {
      emit(AllPlayersReady(
        config: state.config,
        currentWord: state.currentWord!,
        players: updatedPlayers,
      ));
    } else {
      emit(CardChosen(
        config: state.config,
        currentWord: state.currentWord!,
        players: updatedPlayers,
        currentPlayerIndex: state.currentPlayerIndex,
      ));
    }
  }

  // Move to next player
  void moveToNextPlayer() {
    if (state.currentPlayerIndex < state.players.length - 1) {
      emit(PlayerAdded(
        config: state.config,
        currentWord: state.currentWord!,
        players: state.players,
        currentPlayerIndex: state.currentPlayerIndex + 1,
      ));
    }
  }

  // Start voting phase
  void startVoting() {
    emit(VotingStarted(
      config: state.config,
      currentWord: state.currentWord!,
      players: state.players,
    ));
  }


  void eliminatePlayer(String playerId) {
    final updatedPlayers = List<Player>.from(state.players);
    final playerIndex = updatedPlayers.indexWhere((p) => p.id == playerId);

    if (playerIndex != -1) {
      // Mark player as eliminated
      updatedPlayers[playerIndex] = updatedPlayers[playerIndex].copyWith(
        isEliminated: true,
      );

      // Check win conditions
      final alivePlayers = updatedPlayers.where((p) => !p.isEliminated).toList();
      final aliveUndercover = alivePlayers.where((p) => p.isUndercover).length;
      final aliveCivilians = alivePlayers.where((p) => !p.isUndercover).length;

      if (aliveUndercover == 0) {
        // Civilians win
        final winner = alivePlayers.isNotEmpty ? alivePlayers.first : null;
        emit(GameCompleted(
          config: state.config,
          currentWord: state.currentWord!,
          players: updatedPlayers,
          winner: winner,
        ));
      } else if (aliveCivilians == 0) {
        // Undercover win
        final winner = alivePlayers.isNotEmpty
            ? alivePlayers.firstWhere((p) => p.isUndercover)
            : null;
        emit(GameCompleted(
          config: state.config,
          currentWord: state.currentWord!,
          players: updatedPlayers,
          winner: winner,
        ));
      } else {
        // Game continues - update state with eliminated player
        emit(VotingStarted(
          config: state.config,
          currentWord: state.currentWord!,
          players: updatedPlayers,
        ));
      }
    }
  }

  // Reset game
  void resetGame() {
    emit(GameInitial(config: state.config));
  }


  void updateConfig(PlayerConfig newConfig) {
    final currentState = state;

    emit(GameInitial(
      config: newConfig,
      currentWord: currentState.currentWord,
      players: currentState.players,
    ));
  }
}