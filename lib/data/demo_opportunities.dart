import '../models/opportunity.dart';

/// Sample opportunity data used only for UI development.
///
/// This is clearly separated from real user data. These are placeholders with
/// no external links; they will be replaced by a real API/database later.
class DemoOpportunities {
  DemoOpportunities._();

  static final List<Opportunity> all = [
    Opportunity(
      id: 'opp-stem-scholarship',
      title: 'STEM Scholarship',
      organization: 'Global Education Fund',
      type: OpportunityType.scholarship,
      location: 'International',
      description:
          'Funding for young people pursuing science, technology, engineering '
          'or mathematics studies.',
      category: 'Technology',
      eligibility: 'Open to high school and university students.',
    ),
    Opportunity(
      id: 'opp-coding-internship',
      title: 'Coding Internship',
      organization: 'TechBridge',
      type: OpportunityType.internship,
      location: 'Remote',
      description:
          'Hands-on software development internship for beginners and '
          'intermediate learners.',
      category: 'Technology',
      eligibility: 'Basic programming knowledge preferred.',
    ),
    Opportunity(
      id: 'opp-youth-challenge',
      title: 'Youth Innovation Challenge',
      organization: 'Innovation Hub',
      type: OpportunityType.competition,
      location: 'Rwanda',
      description:
          'Annual competition for young innovators to pitch creative '
          'solutions to local challenges.',
      category: 'Business',
    ),
    Opportunity(
      id: 'opp-mentorship-program',
      title: 'Career Mentorship',
      organization: 'Mentor Network',
      type: OpportunityType.mentorship,
      location: 'Remote',
      description:
          'Connect with professionals who guide you through your education '
          'and career choices.',
      category: 'Education',
    ),
    Opportunity(
      id: 'opp-medical-foundation',
      title: 'Health Sciences Foundation Course',
      organization: 'MedAcademy',
      type: OpportunityType.course,
      location: 'Online',
      description:
          'Introductory course covering the fundamentals of health sciences '
          'for future medical students.',
      category: 'Medicine & Health',
    ),
    Opportunity(
      id: 'opp-agri-volunteer',
      title: 'Community Agriculture Project',
      organization: 'Green Roots',
      type: OpportunityType.volunteering,
      location: 'Local',
      description:
          'Volunteer with farmers to learn sustainable agriculture in the '
          'community.',
      category: 'Agriculture',
    ),
  ];
}
