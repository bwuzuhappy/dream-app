import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/widgets/dream_scope.dart';
import 'widgets/dream_form.dart';

/// Screen for recording a brand new dream.
class RecordDreamScreen extends StatefulWidget {
  const RecordDreamScreen({super.key});

  @override
  State<RecordDreamScreen> createState() => _RecordDreamScreenState();
}

class _RecordDreamScreenState extends State<RecordDreamScreen> {
  Future<bool> _onSubmit(DreamFormData data) async {
    final controller = DreamScope.of(context);
    try {
      await controller.addDream(
        title: data.title,
        description: data.description,
        mood: data.mood,
        tags: data.tags,
      );
    } catch (_) {
      return false;
    }
    if (!mounted) return false;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(AppStrings.dreamSaved)));
    Navigator.of(context).pop(true);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.recordDreamTitle)),
      body: SafeArea(
        top: false,
        child: DreamForm(
          submitLabel: AppStrings.saveDream,
          onSubmit: _onSubmit,
        ),
      ),
    );
  }
}
