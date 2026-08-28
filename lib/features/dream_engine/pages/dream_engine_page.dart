import 'package:flutter/material.dart';

import '../data/dream_engine.dart';
import '../models/dream.dart';

class DreamEnginePage extends StatefulWidget {
  const DreamEnginePage({super.key});

  @override
  State<DreamEnginePage> createState() => _DreamEnginePageState();
}

class _DreamEnginePageState extends State<DreamEnginePage> {
  late Dream dream;

  @override
  void initState() {
    super.initState();

    dream = DreamEngine.generateDream(
      'I want to become an architect',
    );
  }

  void toggleGoal(int index) {
    setState(() {
      dream.goals[index].completed =
          !dream.goals[index].completed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = dream.progress;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dream Engine'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _dreamHeader(progress),

          const SizedBox(height: 28),

          const Text(
            'Your roadmap',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Your dream has been broken into achievable steps.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 20),

          ...List.generate(
            dream.goals.length,
            (index) {
              return _goalCard(
                dream.goals[index],
                index,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _dreamHeader(double progress) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6C4EFF),
            Color(0xFF8B72FF),
          ],
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.auto_awesome,
            color: Colors.white,
            size: 32,
          ),

          const SizedBox(height: 18),

          Text(
            dream.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            dream.description,
            style: const TextStyle(
              color: Colors.white70,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 22),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: Colors.white30,
              valueColor:
                  const AlwaysStoppedAnimation(Colors.white),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            '${(progress * 100).round()}% completed',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalCard(DreamGoal goal, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: goal.completed
              ? const Color(0xFF6C4EFF)
              : Colors.black12,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => toggleGoal(index),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: goal.completed
                      ? const Color(0xFF6C4EFF)
                      : const Color(0xFFEDE9FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  goal.completed
                      ? Icons.check
                      : Icons.flag_outlined,
                  color: goal.completed
                      ? Colors.white
                      : const Color(0xFF6C4EFF),
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        decoration: goal.completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      goal.description,
                      style: const TextStyle(
                        color: Colors.grey,
                        height: 1.35,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FF),
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                      child: Text(
                        goal.category,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6C4EFF),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
