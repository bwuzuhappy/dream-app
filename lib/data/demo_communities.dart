import '../models/community.dart';
import '../models/mentor.dart';

/// Sample community data used ONLY for development.
///
/// These communities are clearly fictional and named so the app never
/// presents them as genuine organizations. Member counts are small and clearly
/// placeholder. They will be replaced by a real, moderated community directory.
class DemoCommunities {
  DemoCommunities._();

  static final List<Community> all = [
    Community(
      id: 'comm-future-builders-demo',
      name: 'Future Builders Demo',
      description:
          'A sample community for young people exploring how to build a path '
          'toward their ambitions. Used only for development.',
      category: CommunityType.professionalCommunity.label,
      field: 'General',
      country: 'Rwanda',
      isOnline: false,
      memberCount: 0,
      rules: [
        'Be respectful to everyone.',
        'Share real and helpful information.',
        'Keep personal details private.',
      ],
      tags: ['demo', 'ambition', 'growth'],
      verificationStatus: MentorVerificationStatus.notVerified,
    ),
    Community(
      id: 'comm-young-coders-demo',
      name: 'Young Coders Sandbox',
      description:
          'A sample community for young people learning programming and '
          'building their first projects. Used only for development.',
      category: CommunityType.technologyCommunity.label,
      field: 'Technology',
      isOnline: true,
      memberCount: 0,
      rules: [
        'Ask questions freely and help others.',
        'Never share private data or malicious code.',
        'Keep it friendly and constructive.',
      ],
      tags: ['demo', 'coding', 'technology'],
      verificationStatus: MentorVerificationStatus.notVerified,
    ),
    Community(
      id: 'comm-stem-explorers-demo',
      name: 'STEM Explorers Demo',
      description:
          'A sample community for young people curious about science, '
          'technology, engineering and mathematics. Used only for development.',
      category: CommunityType.scienceCommunity.label,
      field: 'Science',
      isOnline: true,
      memberCount: 0,
      rules: [
        'Respect other members and their goals.',
        'Stay on topic and keep posts relevant.',
        'Do not share personal contact details.',
      ],
      tags: ['demo', 'stem', 'science'],
      verificationStatus: MentorVerificationStatus.notVerified,
    ),
    Community(
      id: 'comm-creative-demo',
      name: 'Creative Minds Demo',
      description:
          'A sample community for young people working on creative projects '
          'such as art, music, writing and design. Used only for development.',
      category: CommunityType.creativeCommunity.label,
      field: 'Arts & Media',
      isOnline: true,
      memberCount: 0,
      rules: [
        'Give respectful and useful feedback.',
        'Respect copyright and intellectual property.',
        'Keep the space positive and encouraging.',
      ],
      tags: ['demo', 'creative', 'arts'],
      verificationStatus: MentorVerificationStatus.notVerified,
    ),
    Community(
      id: 'comm-entrepreneurs-demo',
      name: 'Young Entrepreneurs Demo',
      description:
          'A sample community for young people interested in starting '
          'businesses and building leadership skills. Used only for development.',
      category: CommunityType.entrepreneurshipCommunity.label,
      field: 'Business',
      isOnline: true,
      memberCount: 0,
      rules: [
        'Share ideas openly and support each other.',
        'Never share financial or private information.',
        'Keep discussions productive.',
      ],
      tags: ['demo', 'business', 'entrepreneurship'],
      verificationStatus: MentorVerificationStatus.notVerified,
    ),
    Community(
      id: 'comm-health-demo',
      name: 'Health Futures Demo',
      description:
          'A sample community for young people exploring careers in medicine '
          'and health. Used only for development.',
      category: CommunityType.careerCommunity.label,
      field: 'Medicine & Health',
      isOnline: true,
      memberCount: 0,
      rules: [
        'Respect everyone pursuing their goals.',
        'Do not give or seek medical advice here.',
        'Keep personal health information private.',
      ],
      tags: ['demo', 'health', 'medicine'],
      verificationStatus: MentorVerificationStatus.notVerified,
    ),
  ];
}
