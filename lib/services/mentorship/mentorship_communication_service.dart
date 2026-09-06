/// Placeholder for direct mentorship messaging.
///
/// Per the product scope for this batch, direct (unrestricted) private chat is
/// intentionally NOT implemented. These methods remain placeholders so the UI
/// and future work can call them, but they always return the honest message
/// that moderated messaging is not yet available.
class MentorshipCommunicationService {
  const MentorshipCommunicationService();

  static const String placeholderMessage =
      'Mentorship messaging will be available through a moderated system in a '
      'future version.';

  Future<String> sendMessage({
    required String mentorId,
    required String userId,
    required String text,
  }) async {
    return placeholderMessage;
  }

  Future<List<String>> getMessages({
    required String mentorId,
    required String userId,
  }) async {
    return const [];
  }

  Future<String> reportConversation({
    required String mentorId,
    required String userId,
    required String reason,
  }) async {
    return 'Reporting will be available through a moderated system in a future '
        'version.';
  }

  Future<String> blockUser({
    required String mentorId,
    required String userId,
  }) async {
    return 'Blocking is managed through the moderation system in a future '
        'version.';
  }
}
