import '../../models/opportunity.dart';

/// Abstraction for deadline reminders.
///
/// This is intentionally a stub for now — push/local notifications are NOT
/// implemented in this batch and no notification permissions are requested. The
/// methods prepare the interface so a local-notifications (or push) backend can
/// be plugged in later without changing callers.
abstract class OpportunityReminderService {
  /// Schedules a reminder for an opportunity's deadline.
  ///
  /// Returns whether a reminder was actually scheduled. When the deadline is
  /// unknown or already past, this returns false and does nothing.
  Future<bool> scheduleDeadlineReminder(Opportunity opportunity);

  /// Cancels any previously scheduled reminder for the opportunity.
  Future<void> cancelReminder(String opportunityId);

  /// No-op base implementation used until notifications are wired up.
  factory OpportunityReminderService.noop() => _NoopReminderService();
}

class _NoopReminderService implements OpportunityReminderService {
  @override
  Future<bool> scheduleDeadlineReminder(Opportunity opportunity) async => false;

  @override
  Future<void> cancelReminder(String opportunityId) async {}
}
