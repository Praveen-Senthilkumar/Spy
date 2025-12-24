import 'package:flutter/material.dart';
import '../models/player.dart';

class PlayerCard extends StatelessWidget {
  final Player player;
  final bool isSelectable;

  const PlayerCard({
    super.key,
    required this.player,
    this.isSelectable = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getCardColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getBorderColor(),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Player Icon and Name
          Row(
            children: [
              Icon(
               /* player.isUndercover ? Icons.warning_amber :*/ Icons.people,
                color: _getIconColor(),
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  player.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _getTextColor(),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Player Role
         /* Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _getRoleBackgroundColor(),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              player.isUndercover ? 'UNDERCOVER' : 'CIVILIAN',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: _getRoleTextColor(),
                letterSpacing: 1,
              ),
            ),
          ),*/
          const SizedBox(height: 8),

          // Elimination Status
          if (player.isEliminated)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cancel,
                    color: Colors.red,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'ELIMINATED',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            )
          else if (isSelectable)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.touch_app,
                    color: Colors.blue,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'TAP TO ELIMINATE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Color _getCardColor(BuildContext context) {
    if (player.isEliminated) {
      return Colors.grey.shade200;
    }
    return Theme.of(context).colorScheme.surface;
  }

  Color _getBorderColor() {
    if (player.isEliminated) {
      return Colors.grey;
    }
    return /*player.isUndercover ? Colors.red :*/ Colors.green;
  }

  Color _getIconColor() {
    if (player.isEliminated) {
      return Colors.grey;
    }
    return/* player.isUndercover ? Colors.red :*/ Colors.green;
  }

  Color _getTextColor() {
    if (player.isEliminated) {
      return Colors.grey;
    }
    return Colors.white;
  }

  Color _getRoleBackgroundColor() {
    if (player.isEliminated) {
      return Colors.grey.withOpacity(0.3);
    }
    return player.isUndercover
        ? Colors.red.withOpacity(0.2)
        : Colors.green.withOpacity(0.2);
  }

  Color _getRoleTextColor() {
    if (player.isEliminated) {
      return Colors.grey;
    }
    return player.isUndercover ? Colors.red : Colors.green;
  }
}