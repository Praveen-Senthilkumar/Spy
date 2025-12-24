import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../view_model/game_cubit.dart';
import '../view_model/game_state.dart';
import '../models/player_config.dart';
import 'player_assignment_screen.dart';

class PlayerEntryScreen extends StatelessWidget {
  const PlayerEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Player Entry'),
        centerTitle: true,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          // crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            _buildHeaderSection(),
            const SizedBox(height: 32),
            // Game Setup Card
            _buildGameSetupCard(context),
            const SizedBox(height: 32),
            // Player Configuration
            _buildPlayerConfiguration(context),
            const SizedBox(height: 32),
            // Start Game Button
            _buildStartButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Undercover Game Setup',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.blue.shade800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Set up the number of players and start the game',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 20),
        const Divider(),
      ],
    );
  }

  Widget _buildGameSetupCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.blue.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.groups,
                color: Colors.blue.shade700,
                size: 32,
              ),
              const SizedBox(width: 12),
              Text(
                'How to Play',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildGameRule('🎯 Civilians get the same word'),
          _buildGameRule('🕵️ Undercover gets a different word'),
          _buildGameRule('💬 Players describe their word without saying it'),
          _buildGameRule('🗳️ Vote to eliminate suspected undercover'),
          _buildGameRule('🏆 Civilians win if undercover is eliminated'),
        ],
      ),
    );
  }

  Widget _buildGameRule(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerConfiguration(BuildContext context) {
    return BlocBuilder<GameCubit, GameState>(
      builder: (context, state) {
        final config = state.config;

        return Column(
          children: [
            // Civilian Players
            _buildPlayerTypeCard(
              context: context,
              title: 'Civilian Players',
              icon: Icons.people,
              color: Colors.green,
              count: config.civilianPlayers,
              minCount: 3,
              onIncrement: () => _updateCivilianPlayers(context, true),
              onDecrement: () => _updateCivilianPlayers(context, false),
              description: 'Players who receive the common word',
            ),
            const SizedBox(height: 24),

            // Undercover Players
            _buildPlayerTypeCard(
              context: context,
              title: 'Undercover Players',
              icon: Icons.warning_amber,
              color: Colors.red,
              count: config.undercoverPlayers,
              minCount: 1,
              onIncrement: () => _updateUndercoverPlayers(context, true),
              onDecrement: () => _updateUndercoverPlayers(context, false),
              description: 'Players who receive the different word',
            ),
            const SizedBox(height: 32),

            // Total Players Summary
            _buildTotalPlayersCard(config),
          ],
        );
      },
    );
  }

  Widget _buildPlayerTypeCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required int count,
    required int minCount,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Decrement Button
              _buildCountButton(
                context: context,
                icon: Icons.remove,
                onPressed: onDecrement,
                color: color,
                isEnabled: count > minCount,
              ),

              // Count Display
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),

              // Increment Button
              _buildCountButton(
                context: context,
                icon: Icons.add,
                onPressed: onIncrement,
                color: color,
                isEnabled: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCountButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onPressed,
    required Color color,
    required bool isEnabled,
  }) {
    return SizedBox(
      width: 56,
      height: 56,
      child: ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
          backgroundColor: isEnabled ? color : Colors.grey.shade300,
          foregroundColor: isEnabled ? Colors.white : Colors.grey.shade500,
          elevation: isEnabled ? 4 : 0,
        ),
        child: Icon(icon, size: 24),
      ),
    );
  }

  Widget _buildTotalPlayersCard(PlayerConfig config) {
    final totalPlayers = config.totalPlayers;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade100, Colors.blue.shade200],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Players',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ready to start the game',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.blue.shade600,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.blue.shade800,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$totalPlayers',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartButton(BuildContext context) {
    return BlocBuilder<GameCubit, GameState>(
      builder: (context, state) {
        return SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton(
            onPressed: () {
              _startGame(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 6,
              shadowColor: Colors.blue.withOpacity(0.4),
            ),
            child: Text(
              'Start Game',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  void _updateCivilianPlayers(BuildContext context, bool increment) {
    final cubit = context.read<GameCubit>();
    final config = cubit.state.config;

    final newCount = increment
        ? config.civilianPlayers + 1
        : config.civilianPlayers - 1;

    if (newCount >= 3 && newCount <= 15) {
      final newConfig = config.copyWith(civilianPlayers: newCount);
      cubit.updateConfig(newConfig);
    }
  }

  void _updateUndercoverPlayers(BuildContext context, bool increment) {
    final cubit = context.read<GameCubit>();
    final config = cubit.state.config;

    final newCount = increment
        ? config.undercoverPlayers + 1
        : config.undercoverPlayers - 1;

    if (newCount >= 1 && newCount <= 5) {
      // Check that we don't have more undercover than civilians
      if (newCount < config.civilianPlayers) {
        final newConfig = config.copyWith(undercoverPlayers: newCount);
        cubit.updateConfig(newConfig);
      }
    }
  }

 /* void _updateCivilianPlayers(BuildContext context, bool increment) {
    final cubit = context.read<GameCubit>();
    final config = cubit.state.config;

    final newCount = increment
        ? config.civilianPlayers + 1
        : config.civilianPlayers - 1;

    if (newCount >= 3 && newCount <= 15) {
      final newConfig = config.copyWith(civilianPlayers: newCount);
      // Create a new state with updated config
      final newState = GameInitial(config: newConfig);
      // You'll need to add a method to update config in GameCubit
      // For now, we'll navigate with the config
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => BlocProvider.value(
            value: cubit,
            child: PlayerAssignmentScreen(),
          ),
        ),
      );
    }
  }

  void _updateUndercoverPlayers(BuildContext context, bool increment) {
    final cubit = context.read<GameCubit>();
    final config = cubit.state.config;

    final newCount = increment
        ? config.undercoverPlayers + 1
        : config.undercoverPlayers - 1;

    if (newCount >= 1 && newCount <= 5 && newCount < config.civilianPlayers) {
      final newConfig = config.copyWith(undercoverPlayers: newCount);
      // Similar update as above
    }
  }*/

  void _startGame(BuildContext context) {
    final cubit = context.read<GameCubit>();
    final config = cubit.state.config;

    // Validate game setup
    if (config.civilianPlayers <= config.undercoverPlayers) {
      _showErrorDialog(
        context,
        'Invalid Setup',
        'There must be more civilians than undercover players.',
      );
      return;
    }

    if (config.totalPlayers < 4) {
      _showErrorDialog(
        context,
        'Not Enough Players',
        'You need at least 4 players to start the game.',
      );
      return;
    }

    // Start the game
    cubit.startNewGame(config);

    // Navigate to player assignment screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: cubit,
          child: const PlayerAssignmentScreen(),
        ),
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}