import '../models/mentor.dart';

/// Sample mentor data used ONLY for development.
///
/// These are clearly fictional 'Demo' mentors. They are intentionally named so
/// the app never presents them as real, verified professionals. In production
/// they will be replaced by a real, moderated mentor directory.
///
/// Only [MentorVerificationStatus.verified] mentors show the "Verified Mentor"
/// label. Demo mentors are never marked verified.
class DemoMentors {
  DemoMentors._();

  static final List<Mentor> all = [
    Mentor(
      id: 'mentor-alex-demo',
      displayName: 'Alex Demo',
      headline: 'Demo mentor with a professional background in technology',
      bio:
          'This is a sample mentor profile used during development. Alex Demo '
          'represents a professional in software development to demonstrate '
          'how mentor discovery works.',
      field: 'Technology',
      specialties: ['Software Development', 'Web Development', 'Programming'],
      skills: ['Programming', 'Problem Solving', 'Communication'],
      experienceSummary:
          'Sample experience summary for a developer mentor profile.',
      education: ['BSc Computer Science (sample)'],
      country: 'Rwanda',
      languages: ['English', 'Kinyarwanda'],
      availability: 'Available for general career guidance (sample)',
      verificationStatus: MentorVerificationStatus.notVerified,
      organization: 'Demo Tech Works',
      profileImageUrl: 'alex_demo',
    ),
    Mentor(
      id: 'mentor-jordan-demo',
      displayName: 'Jordan Mentor Demo',
      headline: 'Demo mentor focused on engineering guidance',
      bio:
          'This is a sample mentor profile used during development. Jordan '
          'Mentor Demo represents an engineering professional to demonstrate '
          'mentor matching.',
      field: 'Engineering',
      specialties: ['Civil Engineering', 'Design', 'Project Planning'],
      skills: ['Problem Solving', 'Communication', 'Collaboration'],
      experienceSummary:
          'Sample experience summary for an engineering mentor profile.',
      education: ['MEng Engineering (sample)'],
      country: 'United States',
      languages: ['English', 'Spanish'],
      availability: 'Available for guidance on engineering studies (sample)',
      verificationStatus: MentorVerificationStatus.notVerified,
      organization: 'Demo Engineering',
      profileImageUrl: 'jordan_demo',
    ),
    Mentor(
      id: 'mentor-taylor-demo',
      headline: 'Demo mentor focused on business and careers',
      displayName: 'Taylor Career Demo',
      bio:
          'This is a sample mentor profile used during development. Taylor '
          'Career Demo represents a business professional to demonstrate '
          'career guidance.',
      field: 'Business',
      specialties: ['Entrepreneurship', 'Career Planning', 'Leadership'],
      skills: ['Communication', 'Leadership', 'Problem Solving'],
      experienceSummary:
          'Sample experience summary for a business mentor profile.',
      education: ['MBA (sample)'],
      country: 'United Kingdom',
      languages: ['English'],
      availability: 'Available for career and business guidance (sample)',
      verificationStatus: MentorVerificationStatus.notVerified,
      organization: 'Demo Business Hub',
      profileImageUrl: 'taylor_demo',
    ),
    Mentor(
      id: 'mentor-asa-demo',
      displayName: 'Dr. Asa Demo',
      headline: 'Demo mentor focused on medicine and health',
      bio:
          'This is a sample mentor profile used during development. Dr. Asa '
          'Demo represents a health professional to demonstrate mentor '
          'discovery for health ambitions.',
      field: 'Medicine & Health',
      specialties: ['Nursing', 'Public Health', 'Research'],
      skills: ['Research', 'Communication', 'Problem Solving'],
      experienceSummary:
          'Sample experience summary for a health mentor profile.',
      education: ['Doctor of Medicine (sample)'],
      country: 'Rwanda',
      languages: ['English', 'French', 'Kinyarwanda'],
      availability: 'Available for health career guidance (sample)',
      verificationStatus: MentorVerificationStatus.notVerified,
      organization: 'Demo Health Centre',
      profileImageUrl: 'asa_demo',
    ),
    Mentor(
      id: 'mentor-sami-demo',
      displayName: 'Sami Demo',
      headline: 'Demo mentor focused on science and innovation',
      bio:
          'This is a sample mentor profile used during development. Sami Demo '
          'represents a science professional to demonstrate mentor discovery.',
      field: 'Science',
      specialties: ['Research', 'Data Science', 'Innovation'],
      skills: ['Research', 'Problem Solving', 'Critical Thinking'],
      experienceSummary:
          'Sample experience summary for a science mentor profile.',
      education: ['PhD Computational Science (sample)'],
      country: 'Kenya',
      languages: ['English', 'Swahili'],
      availability: 'Available for research and study guidance (sample)',
      verificationStatus: MentorVerificationStatus.notVerified,
      organization: 'Demo Research Lab',
      profileImageUrl: 'sami_demo',
    ),
  ];
}
