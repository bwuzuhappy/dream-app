import '../../models/opportunity.dart';

/// Human-friendly, calculation-based deadlines.
///
/// Uses the actual current date/time — nothing is hardcoded. A deadline that has
/// already passed is never shown as open.
class DeadlineService {
  DeadlineService({this.closingSoonDays = 7});

  /// How many days out a deadline counts as "closing soon". Configurable; the
  /// default is 7 days.
  final int closingSoonDays;

  /// Whole-days between [now] and [deadline]. Negative when the deadline has
  /// passed. `null` when there is no deadline.
  int? daysUntilDeadline(DateTime? deadline, DateTime now) {
    if (deadline == null) return null;
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(deadline.year, deadline.month, deadline.day);
    return end.difference(start).inDays;
  }

  /// A display label for how far away the deadline is.
  String describe(Opportunity opportunity, DateTime now) {
    final deadline = opportunity.deadline;
    if (deadline == null) return 'No deadline';

    final days = daysUntilDeadline(deadline, now);
    if (days == null) return 'No deadline';

    if (days < 0) return 'Closed';
    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    if (days == 7) return '1 week left';
    if (days < 7) return '$days days left';
    return 'Closing soon';
  }

  /// Whether the deadline is within the closing-soon window (default ≤ 7 days)
  /// and has not already passed.
  bool isClosingSoon(Opportunity opportunity, DateTime now) {
    final days = daysUntilDeadline(opportunity.deadline, now);
    if (days == null) return false;
    return days >= 0 && days <= closingSoonDays;
  }

  /// Whether the opportunity's start date has not yet arrived (Upcoming).
  bool isUpcoming(Opportunity opportunity, DateTime now) {
    final start = opportunity.startDate;
    if (start == null) return false;
    return start.isAfter(now);
  }
}
