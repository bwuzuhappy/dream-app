import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/dream_symbol.dart';

/// Displays a single dream symbol with its name, whether it was strongly
/// present, and a suggestive possible association. Never treats a symbol as
/// having a single universal meaning.
class SymbolCard extends StatelessWidget {
  const SymbolCard({super.key, required this.symbol});

  final DreamSymbol symbol;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _symbolIcon(),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        symbol.name,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _presencePill(),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  symbol.description,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.textSecondary, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _symbolIcon() {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Center(
        child: symbol.emoji.isNotEmpty
            ? Text(symbol.emoji, style: const TextStyle(fontSize: 24))
            : Icon(symbol.icon, color: AppColors.primary, size: 24),
      ),
    );
  }

  Widget _presencePill() {
    final color = switch (symbol.presence) {
      SymbolPresence.stronglyPresent => AppColors.success,
      SymbolPresence.possiblyPresent => AppColors.warning,
      SymbolPresence.subtle => AppColors.textMuted,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        symbol.presenceLabel,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
