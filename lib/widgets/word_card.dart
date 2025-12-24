import 'package:flutter/material.dart';

class WordCard extends StatelessWidget {
  final String word;
  final String description;
  final bool isUndercover;
  final bool isRevealed;
  final VoidCallback? onTap;

  const WordCard({
    super.key,
    required this.word,
    required this.description,
    this.isUndercover = false,
    this.isRevealed = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: /*isUndercover ? Colors.red.withOpacity(0.1) :*/ Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.green,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isRevealed) ...[
              Text(
                word,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: /*isUndercover ? Colors.red :*/ Colors.green,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Visibility(
                visible: false,
                child: Text(
                  isUndercover ? 'Undercover Word' : 'Civilian Word',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isUndercover ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ] else ...[
              Icon(
                Icons.question_mark,
                size: 48,
                color: Colors.grey.shade600,
              ),
              const SizedBox(height: 8),
              Text(
                'Tap to reveal',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Visibility(
              visible: false,
              child: Text(
                description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}