import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/widgets/dream_scope.dart';
import '../../models/dream.dart';
import 'widgets/dream_form.dart';

/// Screen for editing an existing dream, reusing the same form as Record.
class EditDreamScreen extends StatefulWidget {
  const EditDreamScreen({super.key, required this.dream});

  final Dream dream;

  @override
  State<EditDreamScreen> createState() => _EditDreamScreenState();
}

class _EditDreamScreenState extends State<EditDreamScreen> {
  Future<bool> _onSubmit(DreamFormData data) async {
    final controller = DreamScope.of(context);
    final updated = widget.dream.copyWith(
      title: data.title,
      description: data.description,
      mood: data.mood,
      tags: data.tags,
    );
    try {
      await controller.updateDream(updated);
    } catch (_) {
      return false;
    }
    if (!mounted) return false;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(AppStrings.dreamUpdated)));
    Navigator.of(context).pop(true);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.editDreamTitle)),
      body: SafeArea(
        top: false,
        child: DreamForm(
          initialDream: widget.dream,
          submitLabel: AppStrings.saveDream,
          onSubmit: _onSubmit,
        ),
      ),
    );
  }
}
