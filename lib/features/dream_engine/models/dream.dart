class Dream {
  final String title;
  final String description;
  final List<DreamGoal> goals;

  Dream({
    required this.title,
    required this.description,
    required this.goals,
  });

  double get progress {
    if (goals.isEmpty) return 0;

    final completed = goals.where((goal) => goal.completed).length;
    return completed / goals.length;
  }
}

class DreamGoal {
  final String title;
  final String description;
  final String category;
  bool completed;

  DreamGoal({
    required this.title,
    required this.description,
    required this.category,
    this.completed = false,
  });
}
