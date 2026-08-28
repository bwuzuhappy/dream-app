import '../models/dream.dart';

class DreamEngine {
  static Dream generateDream(String dream) {
    final input = dream.toLowerCase();

    if (input.contains('architect')) {
      return Dream(
        title: 'Become an Architect',
        description:
            'Build the knowledge, skills, experience and connections needed to become an architect.',
        goals: [
          DreamGoal(
            title: 'Master the fundamentals',
            description:
                'Strengthen mathematics, design thinking, drawing and spatial reasoning.',
            category: 'Foundation',
          ),
          DreamGoal(
            title: 'Learn architecture',
            description:
                'Study architectural principles, history, structures and design.',
            category: 'Knowledge',
          ),
          DreamGoal(
            title: 'Develop design skills',
            description:
                'Practice sketching, visual communication and architectural thinking.',
            category: 'Skills',
          ),
          DreamGoal(
            title: 'Learn digital tools',
            description:
                'Learn CAD, 3D modelling and architectural visualization.',
            category: 'Technology',
          ),
          DreamGoal(
            title: 'Build a portfolio',
            description:
                'Create projects that demonstrate your creativity and technical ability.',
            category: 'Portfolio',
          ),
          DreamGoal(
            title: 'Find mentors',
            description:
                'Connect with architects, students and professionals.',
            category: 'Network',
          ),
          DreamGoal(
            title: 'Find opportunities',
            description:
                'Discover scholarships, competitions, internships and programs.',
            category: 'Opportunities',
          ),
          DreamGoal(
            title: 'Prepare for university',
            description:
                'Research universities, requirements, applications and scholarships.',
            category: 'Education',
          ),
        ],
      );
    }

    return Dream(
      title: dream,
      description:
          'Your Dream Engine will help turn this dream into a practical journey.',
      goals: [
        DreamGoal(
          title: 'Understand your dream',
          description: 'Define what success means to you.',
          category: 'Foundation',
        ),
        DreamGoal(
          title: 'Build the required skills',
          description: 'Identify and develop the skills you need.',
          category: 'Skills',
        ),
        DreamGoal(
          title: 'Create your first project',
          description: 'Turn your knowledge into something real.',
          category: 'Experience',
        ),
        DreamGoal(
          title: 'Find opportunities',
          description: 'Look for people, programs and opportunities.',
          category: 'Opportunities',
        ),
        DreamGoal(
          title: 'Build your network',
          description: 'Connect with people who can help you grow.',
          category: 'Network',
        ),
      ],
    );
  }
}
