import 'dart:core';

import 'enums.dart';
import 'opportunity.dart';

/// A composable set of filters used to narrow opportunity listings.
///
/// Multiple dimensions can be combined, e.g. Scholarship + International +
/// Undergraduate + Funding. A `null` field means "no constraint" for that
/// dimension.
class OpportunityFilter {
  const OpportunityFilter({
    this.types,
    this.categories,
    this.countries,
    this.educationLevels,
    this.remote,
    this.international,
    this.funding,
    this.free,
    this.deadlineWithinDays,
  });

  /// When present, only include opportunities of these types.
  final Set<OpportunityType>? types;

  /// Only include opportunities whose category is in this set (case-insensitive
  /// match on the stored category string).
  final Set<String>? categories;

  /// Only include opportunities located in one of these countries / regions.
  /// "International" and "Remote" can also appear here, but remote is a separate
  /// boolean (an international opportunity may still require physical
  /// attendance).
  final Set<String>? countries;

  /// Only include opportunities whose education levels intersect this set.
  final Set<EducationLevel>? educationLevels;

  /// When non-null, requires (true) or excludes (false) remote opportunities.
  final bool? remote;

  /// When non-null, requires (true) or excludes (false) international
  /// opportunities.
  final bool? international;

  /// Only include opportunities with this funding type (or better is not
  /// implied — an exact match on the funding field).
  final Set<FundingType>? funding;

  /// When non-null, requires (true) or excludes (false) free opportunities.
  final bool? free;

  /// Only include opportunities whose deadline is within this many days, when
  /// they have a deadline.
  final int? deadlineWithinDays;
}
