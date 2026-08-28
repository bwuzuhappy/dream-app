import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_transitions.dart';
import '../../core/widgets/dream_card.dart';
import '../../core/widgets/dream_scope.dart';
import '../../core/widgets/dream_search_bar.dart';
import '../../core/widgets/empty_dream_state.dart';
import '../../models/dream.dart';
import 'dream_detail_screen.dart';
import 'record_dream_screen.dart';
import 'widgets/dream_filter_sheet.dart';

/// The journal page listing all recorded dreams with search and filters.
class DreamsScreen extends StatefulWidget {
  const DreamsScreen({super.key});

  @override
  State<DreamsScreen> createState() => _DreamsScreenState();
}

class _DreamsScreenState extends State<DreamsScreen> {
  String _query = '';
  DreamFilters _filters = const DreamFilters();

  Future<void> _record() async {
    await Navigator.of(context).push(fadePageRoute(const RecordDreamScreen()));
  }

  void _openDream(Dream dream) {
    Navigator.of(context)
        .push(fadePageRoute(DreamDetailScreen(dreamId: dream.id)));
  }

  Future<void> _openFilters() async {
    final result = await showDreamFilterSheet(context, _filters);
    if (result != null) {
      setState(() => _filters = result);
    }
  }

  List<Dream> _applyFilters(List<Dream> dreams) {
    var filtered = dreams;

    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      filtered = filtered.where((d) {
        return d.title.toLowerCase().contains(q) ||
            d.description.toLowerCase().contains(q) ||
            d.tags.any((t) => t.toLowerCase().contains(q));
      }).toList();
    }

    if (_filters.mood != null) {
      filtered = filtered.where((d) => d.mood == _filters.mood).toList();
    }

    switch (_filters.date) {
      case DreamDateFilter.today:
        filtered = _inRange(
          filtered,
          DateTimeRange(
            start: _startOfDay(DateTime.now()),
            end: _startOfDay(DateTime.now()).add(const Duration(days: 1)),
          ),
        );
        break;
      case DreamDateFilter.thisWeek:
        final today = _startOfDay(DateTime.now());
        final start = today.subtract(const Duration(days: 6));
        filtered = _inRange(
          filtered,
          DateTimeRange(start: start, end: today.add(const Duration(days: 1))),
        );
        break;
      case DreamDateFilter.thisMonth:
        final now = DateTime.now();
        final start = DateTime(now.year, now.month, 1);
        final end = DateTime(now.year, now.month + 1, 1);
        filtered = _inRange(filtered, DateTimeRange(start: start, end: end));
        break;
      case DreamDateFilter.allTime:
        break;
    }

    return filtered;
  }

  DateTime _startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

  List<Dream> _inRange(List<Dream> dreams, DateTimeRange range) {
    return dreams.where((d) {
      final day = _startOfDay(d.createdAt);
      return !day.isBefore(range.start) && day.isBefore(range.end);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final controller = DreamScope.of(context);
    final dreams = controller.dreams;
    final filtered = _applyFilters(dreams);
    final emptyJournal = controller.hasLoaded && dreams.isEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.myDreams)),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.screenPaddingH,
                AppConstants.spacingS,
                AppConstants.screenPaddingH,
                AppConstants.spacingM,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: DreamSearchBar(
                      query: _query,
                      onQueryChanged: (value) => setState(() => _query = value),
                      onFilterTap: _openFilters,
                      filterActive: _filters.isActive,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingM),
                  Builder(
                    builder: (context) => IconButton.filled(
                      onPressed: _record,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      tooltip: AppStrings.recordDreamTitle,
                      icon: const Icon(Icons.add),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _buildBody(
                loading: controller.loading,
                emptyJournal: emptyJournal,
                filtered: filtered,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody({
    required bool loading,
    required bool emptyJournal,
    required List<Dream> filtered,
  }) {
    if (loading) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
    }

    if (emptyJournal) {
      return EmptyDreamState(onRecord: _record);
    }

    if (filtered.isEmpty) {
      return const _NoResultsState();
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.screenPaddingH,
        AppConstants.spacingS,
        AppConstants.screenPaddingH,
        AppConstants.spacingXL,
      ),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppConstants.spacingM),
      itemBuilder: (context, index) {
        final dream = filtered[index];
        final analyzed = DreamScope.analysisOf(context).hasAnalysis(dream.id);
        return DreamCard(
          dream: dream,
          analyzed: analyzed,
          onTap: () => _openDream(dream),
        );
      },
    );
  }
}

class _NoResultsState extends StatelessWidget {
  const _NoResultsState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off, color: AppColors.textMuted, size: 48),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            AppStrings.noResultsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            AppStrings.noResultsBody,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
