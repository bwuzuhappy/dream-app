import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/opportunity_card.dart';
import '../../models/opportunity.dart';

/// Opportunities tab: discover scholarships, courses, internships and more.
class OpportunitiesScreen extends StatefulWidget {
  const OpportunitiesScreen({super.key});

  @override
  State<OpportunitiesScreen> createState() => _OpportunitiesScreenState();
}

class _OpportunitiesScreenState extends State<OpportunitiesScreen> {
  final _searchController = TextEditingController();
  OpportunityType? _filter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);

    // Rebuild results from current search + filter state.
    final list = controller.searchOpportunities(
      query: _searchController.text,
      type: _filter,
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingXS),
          Text(
            AppStrings.discoverOpportunities,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          AppTextField(
            controller: _searchController,
            hint: AppStrings.searchOpportunities,
            prefixIcon: Icons.search,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppConstants.spacingM),
          _filterBar(context),
          const SizedBox(height: AppConstants.spacingL),
          if (list.isEmpty)
            _EmptyOpportunities()
          else
            for (final opportunity in list)
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                child: OpportunityCard(opportunity: opportunity),
              ),
          const SizedBox(height: AppConstants.spacingXL),
        ],
      ),
    );
  }

  Widget _filterBar(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: const Text(AppStrings.allTypes),
            selected: _filter == null,
            showCheckmark: false,
            onSelected: (_) => setState(() => _filter = null),
          ),
          const SizedBox(width: AppConstants.spacingS),
          for (final type in OpportunityType.values) ...[
            ChoiceChip(
              label: Text(type.label),
              selected: _filter == type,
              showCheckmark: false,
              onSelected: (_) => setState(() => _filter = type),
            ),
            const SizedBox(width: AppConstants.spacingS),
          ],
        ],
      ),
    );
  }
}

class _EmptyOpportunities extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXXL),
      child: Column(
        children: [
          const Icon(Icons.search_off, size: 40, color: AppColors.textMuted),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            AppStrings.noOpportunitiesTitle,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            AppStrings.noOpportunitiesBody,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}