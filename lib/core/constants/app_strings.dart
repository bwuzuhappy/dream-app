/// Centralized string literals for the Dream app.
class AppStrings {
  AppStrings._();

  static const String appName = 'Dream App';
  static const String tagline = 'Journal your dreams';

  // Greetings
  static const String greetingMorning = 'Good morning';
  static const String greetingAfternoon = 'Good afternoon';
  static const String greetingEvening = 'Good evening';
  static const String greetingPrefix = ',';

  // Home
  static const String homePrompt = 'What did you dream about?';
  static const String captureDream = 'Capture a dream';
  static const String captureDreamBody =
      'Your dreams can reveal patterns, feelings and ideas worth remembering.';
  static const String recordDream = 'Record a Dream';
  static const String recentDreams = 'Recent Dreams';
  static const String seeAll = 'See all';
  static const String homeEmptyTitle = 'No dreams recorded yet';
  static const String homeEmptyBody = 'Start your journal tonight.';

  // Dreams
  static const String myDreams = 'My Dreams';
  static const String recordDreamShort = 'Record Dream';
  static const String emptyJournalTitle = 'Your dream journal is empty';
  static const String emptyJournalBody =
      'Capture your first dream before the details fade away.';
  static const String recordFirstDream = 'Record Your First Dream';
  static const String searchDreams = 'Search your dreams...';
  static const String noResultsTitle = 'No dreams found';
  static const String noResultsBody = 'Try another search term.';

  // Record / Edit form
  static const String recordDreamTitle = 'Record a Dream';
  static const String editDreamTitle = 'Edit Dream';
  static const String titleLabel = 'Dream title';
  static const String titleHint = 'Enter a title...';
  static const String descriptionLabel = 'What happened?';
  static const String descriptionHint = 'Tell your dream...';
  static const String moodPrompt = 'How did you feel?';
  static const String tagsPrompt = 'Tags';
  static const String addTag = 'Add tag';
  static const String saveDream = 'Save Dream';
  static const String saving = 'Saving...';
  static const String titleRequired = 'Please enter a title';
  static const String descriptionRequired = 'Please describe your dream';
  static const String dreamSaved = 'Dream saved';
  static const String dreamUpdated = 'Dream updated';
  static const String dreamDeleted = 'Dream deleted';
  static const String saveError =
      'Something went wrong. Your dream wasn\'t saved. Please try again.';

  // Tag dialog
  static const String newTagTitle = 'Add a tag';
  static const String tagHint = 'e.g. flying, water, school';
  static const String add = 'Add';
  static const String cancel = 'Cancel';
  static const String duplicateTag = 'That tag already exists';

  // Detail
  static const String moodLabel = 'Mood';
  static const String dateLabel = 'Recorded';
  static const String tagsLabel = 'Tags';
  static const String dreamLabel = 'Dream';

  // Analysis
  static const String analyzeDream = 'Analyze Dream';
  static const String viewAnalysis = 'View Analysis';
  static const String analysisAvailableTitle = 'Analysis available';
  static const String analysisAvailableBody = 'View your dream insights';
  static const String analyzeDreamBody =
      'Explore possible themes, symbols and emotions.';
  static const String dreamAnalysisTitle = 'Dream Analysis';
  static const String dreamLangImportEntry = 'A possible interpretation';
  static const String overallInterpretation = 'Overall Interpretation';
  static const String emotionalLandscape = 'Emotional Landscape';
  static const String dreamSymbols = 'Dream Symbols';
  static const String possibleThemes = 'Possible Themes';
  static const String possibleMeanings = 'Possible Meanings';
  static const String questionsToReflectOn = 'Questions to Reflect On';
  static const String saveAnalysis = 'Save Analysis';
  static const String analyze = 'Analyze';
  static const String tryAgain = 'Try Again';
  static const String analysisSaved = 'Analysis saved';
  static const String analysisFailedTitle = 'We couldn\'t analyze this dream';
  static const String analysisFailedBody =
      'Something went wrong while generating your reflection.';
  static const String analysisDisclaimer =
      'Dream interpretations are reflective possibilities, not predictions or '
      'professional advice.';
  static const String noSymbolsFound = 'No clear symbols were identified.';
  static const String noEmotionsFound =
      'No strong emotional signals were identified.';
  static const String loadingMain = 'Dreaming up insights...';
  static const String loadingSubtitle =
      'Exploring the themes and emotions within your dream.';
  static const String loadingMsgThemes = 'Looking for recurring themes...';
  static const String loadingMsgPatterns = 'Exploring emotional patterns...';
  static const String loadingMsgSymbols = 'Identifying dream symbols...';
  static const String loadingMsgConnect = 'Connecting the details...';
  static const String loadingMsgReflection = 'Preparing your reflection...';
  static const String analyzedBadge = 'Analyzed';
  static const String demoProviderNotice =
      'Demo analysis · local only · no real AI connected';
  static const String edit = 'Edit';
  static const String delete = 'Delete';
  static const String deleteTitle = 'Delete this dream?';
  static const String deleteBody =
      'This dream will be removed from your journal.';

  // Filters
  static const String filter = 'Filter';
  static const String moodFilter = 'Mood';
  static const String dateFilter = 'Date';
  static const String allMoods = 'All';
  static const String allTime = 'All time';
  static const String today = 'Today';
  static const String thisWeek = 'This week';
  static const String thisMonth = 'This month';
  static const String viewAllDreams = 'View all dreams';

  // Insights
  static const String insightsTitle = 'Your Dream Insights';
  static const String totalDreams = 'Total dreams';
  static const String dreamsThisWeek = 'Dreams this week';
  static const String mostCommonMood = 'Most common mood';
  static const String currentStreak = 'Current streak';
  static const String recurringSymbols = 'Recurring symbols';
  static const String dreamPatterns = 'Dream patterns';
  static const String comingSoon = 'Coming soon';
  static const String notEnoughData = 'Not enough data yet';
  static const String insightsSubtitle = 'Your sleep & dream trends';

  // Profile
  static const String profileTitle = 'Profile';
  static const String dreamJourney = 'Your Dream Journey';
  static const String dreamsRecorded = 'Dreams recorded';
  static const String dreamsAnalyzed = 'Dreams analyzed';

  // Settings rows
  static const String notifications = 'Notifications';
  static const String appearance = 'Appearance';
  static const String privacy = 'Privacy';
  static const String about = 'About';
}
