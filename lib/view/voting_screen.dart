import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spy_a/view/results_screen.dart';
import '../models/player.dart';
import '../view_model/game_cubit.dart';
import '../view_model/game_state.dart';
import '../widgets/player_card.dart';

class VotingScreen extends StatelessWidget {
  const VotingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GameCubit, GameState>(
      listener: (context, state) {
        if (state is GameCompleted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const ResultsScreen(),
            ),
          );
        }
      },
      builder: (context, state) {
        final alivePlayers = state.players.where((p) => !p.isEliminated).toList();
        final undercoverPlayers = alivePlayers.where((p) => p.isUndercover).toList();
        final civilianPlayers = alivePlayers.where((p) => !p.isUndercover).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Voting - Eliminate Players'),
            elevation: 4,
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Instructions
                _buildInstructions(alivePlayers.length, undercoverPlayers.length, civilianPlayers.length),
                const SizedBox(height: 24),

                // Alive Players List
                Expanded(
                  child: _buildPlayersList(context, alivePlayers),
                ),

                // Game Status
                _buildGameStatus(context, undercoverPlayers.length, civilianPlayers.length),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInstructions(int totalAlive, int undercoverAlive, int civiliansAlive) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.purple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Elimination Phase',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.purple.shade800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Click on any player to eliminate them',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap a player card to eliminate that player',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 12),
          _buildStatusBadge('Alive Players', '$totalAlive', Colors.blue),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatusBadge('Undercover', '$undercoverAlive', Colors.red),
              const SizedBox(width: 12),
              _buildStatusBadge('Civilians', '$civiliansAlive', Colors.green),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayersList(BuildContext context, List<Player> alivePlayers) {
    if (alivePlayers.isEmpty) {
      return const Center(
        child: Text(
          'No players remaining',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: alivePlayers.length,
      itemBuilder: (context, index) {
        final player = alivePlayers[index];

        return GestureDetector(
          onTap: () => _eliminatePlayer(context, player),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: PlayerCard(
              player: player,
              isSelectable: true,
            ),
          ),
        );
      },
    );
  }

  Widget _buildGameStatus(BuildContext context, int undercoverAlive, int civiliansAlive) {
    // Check win conditions
    String statusMessage = '';
    Color statusColor = Colors.blue;

    if (undercoverAlive == 0) {
      statusMessage = '🎉 Civilians Win! All undercover eliminated!';
      statusColor = Colors.green;
    } else if (civiliansAlive == 0) {
      statusMessage = '🕵️ Undercover Win! All civilians eliminated!';
      statusColor = Colors.red;
    } else if (undercoverAlive >= civiliansAlive) {
      statusMessage = '⚠️ Undercover are winning! Eliminate more undercover!';
      statusColor = Colors.orange;
    } else {
      statusMessage = '🎯 Keep eliminating suspected undercover!';
      statusColor = Colors.blue;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Game Status',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            statusMessage,
            style: TextStyle(
              fontSize: 14,
              color: statusColor,
            ),
          ),
          const SizedBox(height: 12),

          // Show game over buttons or continue message
          if (undercoverAlive == 0 || civiliansAlive == 0)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // The BLoC listener will handle navigation automatically
                  // when GameCompleted state is emitted
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: statusColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Game Over - View Results',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            )
          else
            Text(
              'Tap any player card to eliminate them',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }

  void _eliminatePlayer(BuildContext context, Player player) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminate Player'),
        content: Text(
          'Are you sure you want to eliminate ${player.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _confirmElimination(context, player);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminate'),
          ),
        ],
      ),
    );
  }

  void _confirmElimination(BuildContext context, Player player) {
    final cubit = context.read<GameCubit>();

    // Call the BLoC method to eliminate the player
    cubit.eliminatePlayer(player.id);

    // Show elimination message
    final alivePlayers = cubit.state.players.where((p) => !p.isEliminated).toList();
    final undercoverAlive = alivePlayers.where((p) => p.isUndercover).length;
    final civiliansAlive = alivePlayers.where((p) => !p.isUndercover).length;

    _showEliminationMessage(context, player, undercoverAlive, civiliansAlive);
  }

  void _showEliminationMessage(BuildContext context, Player player, int undercoverAlive, int civiliansAlive) {
    String message = '${player.name} has been eliminated!\n';
    message += player.isUndercover
        ? 'They were an Undercover! 🕵️\n'
        : 'They were a Civilian! 👨‍👩‍👧‍👦\n';

    message += '\nRemaining: $undercoverAlive Undercover, $civiliansAlive Civilians';

    // Show snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: player.isUndercover ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}