import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spy_a/view/voting_screen.dart';
import '../view_model/game_cubit.dart';
import '../view_model/game_state.dart';
import '../widgets/name_input_dialog.dart';
import '../widgets/word_card.dart';

class PlayerAssignmentScreen extends StatefulWidget {
  const PlayerAssignmentScreen({super.key});

  @override
  State<PlayerAssignmentScreen> createState() => _PlayerAssignmentScreenState();
}

class _PlayerAssignmentScreenState extends State<PlayerAssignmentScreen> {
  String? _currentPlayerName;
  bool _showWordCard = false;

  @override
  void initState() {
    super.initState();
    // Load words when screen starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GameCubit>().loadWords();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GameCubit, GameState>(
      listener: (context, state) {
        if (state is GameWordLoaded && state.players.isEmpty) {
          // First player - show name input
          _showNameInputDialog(context);
        } else if (state is PlayerAdded) {
          // Player added - show card choosing
          _currentPlayerName = state.players.last.name;
          context.read<GameCubit>().startPlayerChoosing();
        } else if (state is AllPlayersReady) {
          // All players ready - move to voting
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const VotingScreen(),
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Player Assignment'),
            elevation: 4,
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, GameState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is GameError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error,
              color: Colors.red,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              state.errorMessage!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.read<GameCubit>().loadWords(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.currentWord == null) {
      return const Center(child: Text('Loading words...'));
    }

    final currentPlayer = state.currentPlayerIndex < state.players.length
        ? state.players[state.currentPlayerIndex]
        : null;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Game Info
           /* _buildGameInfo(state),
            const SizedBox(height: 24),*/
      
            // Current Player Info
            if (_currentPlayerName != null)
              _buildCurrentPlayerInfo(_currentPlayerName!, state),
            const SizedBox(height: 32),
      
            // Word Card
            if (state is PlayerChoosingCard || _showWordCard)
              _buildWordCardSection(context, state),
            const SizedBox(height: 32),
      
            // Players List
            _buildPlayersList(state),
            const SizedBox(height: 24),
      
            // Progress
            _buildProgressIndicator(state),
          ],
        ),
      ),
    );
  }



  Widget _buildCurrentPlayerInfo(String playerName, GameState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue),
      ),
      child: Row(
        children: [
          Icon(
            Icons.person,
            color: Colors.blue,
            size: 32,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Player',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  playerName,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordCardSection(BuildContext context, GameState state) {
    return Column(
      children: [
        Text(
          'Your Secret Word',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        WordCard(
          word: state.players[state.currentPlayerIndex].word,
          description: "",
          isUndercover: state.players[state.currentPlayerIndex].isUndercover,
          isRevealed: _showWordCard,
          onTap: () {
            if (!_showWordCard) {
              setState(() => _showWordCard = true);
            }
          },
        ),
        const SizedBox(height: 24),
        if (_showWordCard)
          ElevatedButton(
            onPressed: () {
              context.read<GameCubit>().markCardChosen();
              setState(() => _showWordCard = false);
              _moveToNextPlayer(context, state);
            },
            child: const Text('I Got My Word'),
          ),
      ],
    );
  }

  Widget _buildPlayersList(GameState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Players',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.4,
          ),
          itemCount: state.players.length,
          itemBuilder: (context, index) {
            final player = state.players[index];
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: player.hasChosenCard
                    ? Colors.green.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: player.hasChosenCard ? Colors.green : Colors.grey,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                     Icons.people,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          player.name,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          player.hasChosenCard ? 'Ready' : 'Waiting...',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: player.hasChosenCard ? Colors.green : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildProgressIndicator(GameState state) {
    return LinearProgressIndicator(
      value: state.players.length / state.config.totalPlayers,
      backgroundColor: Colors.grey.shade300,
      valueColor: AlwaysStoppedAnimation<Color>(
        Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _showNameInputDialog(BuildContext context) {

    /*String playerCount= "1";

    if(_currentPlayerName!=null){
        int player =int.parse(_currentPlayerName ?? "0");
        playerCount= (player + 1).toString();
    }*/

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => NameInputDialog(
        title: 'Next Player',
        hintText: 'Enter player name...',
        buttonText: 'Continue',
        onSubmit: (name) {
          context.read<GameCubit>().addPlayer(name);
        },
      ),
    );
  }

  void _moveToNextPlayer(BuildContext context, GameState state) {
    if (state.players.length < state.config.totalPlayers) {
      // More players to add
      Future.delayed(const Duration(milliseconds: 500), () {
        _showNameInputDialog(context);
      });
    } else if (state.currentPlayerIndex < state.players.length - 1) {
      // Move to next existing player
      Future.delayed(const Duration(milliseconds: 500), () {
        context.read<GameCubit>().moveToNextPlayer();
      });
    }
  }
}