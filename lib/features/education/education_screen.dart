import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_transitions.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_header.dart';
import '../../models/course.dart';
import '../../models/learning_resource.dart';
import 'course_detail_screen.dart';
import 'learning_path_screen.dart';
import 'widgets/course_card.dart';
import 'widgets/education_category_chip.dart';
import 'widgets/learning_path_card.dart';
import 'widgets/recommended_learning_card.dart';
import 'widgets/skill_requirement_card.dart';

/// The Education & Learning Hub. Provides access to the learning path,
/// recommended skills, courses and resources. It is opened from Home and My
/// Dream (not via the bottom navigation).
class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool? _freeFilter;
  LearningLevel? _levelFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final dream = controller.dream;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.learnHubTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingXS),
          _HubHeader(dreamTitle: dream?.title),
          const SizedBox(height: AppConstants.spacingXL),

          if (controller.hasLearningPath) ...[
            LearningPathCard(
              path: controller.learningPath!,
              onTap: () => Navigator.of(context).push(
                appPageRoute(const LearningPathScreen()),
              ),
            ),
            const SizedBox(height: AppConstants.spacingXL),
          ] else ...[
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.rocket_launch_outlined, color: AppColors.primary),
                  const SizedBox(width: AppConstants.spacingL),
                  Expanded(
                    child: Text(
                      AppStrings.buildYourLearningPathHint,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacingXL),
          ],

          if (controller.recommendedSkills.isNotEmpty) ...[
            SectionHeader(title: AppStrings.skillsYoullNeed),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                const SkillProgressCaption(),
              ],
            ),
            const SizedBox(height: AppConstants.spacingM),
            for (final skill in controller.recommendedSkills)
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                child: SkillRequirementCard(
                  skill: skill,
                  progress: controller.skillLearningProgress(skill),
                ),
              ),
            const SizedBox(height: AppConstants.spacingXS),
          ],

          if (controller.recommendedNextModules.isNotEmpty) ...[
            SectionHeader(title: AppStrings.nextModulesLabel),
            const SizedBox(height: AppConstants.spacingM),
            for (final module in controller.recommendedNextModules.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                child: _NextModuleRow(moduleTitle: module.title, skill: module.skill),
              ),
            const SizedBox(height: AppConstants.spacingXS),
          ],

          SectionHeader(title: AppStrings.recommendedCourses),
          const SizedBox(height: AppConstants.spacingM),
          if (controller.recommendedCourses.isEmpty)
            _EmptyNote(text: AppStrings.noCoursesYet)
          else
            for (final course in controller.recommendedCourses.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                child: CourseCard(
                  course: course,
                  onExplore: () => _openCourse(context, course),
                ),
              ),
          const SizedBox(height: AppConstants.spacingXXL),

          SectionHeader(title: AppStrings.browseAllCourses),
          const SizedBox(height: AppConstants.spacingM),
          _CourseSearchCard(
            controllerText: _searchController,
            freeFilter: _freeFilter,
            levelFilter: _levelFilter,
            showAll: () => _openCourseBrowser(context),
            onFreeChanged: (v) => setState(() => _freeFilter = v),
            onLevelChanged: (v) => setState(() => _levelFilter = v),
          ),
          const SizedBox(height: AppConstants.spacingXXL),

          if (controller.recommendedResources.isNotEmpty) ...[
            SectionHeader(title: AppStrings.recommendedResources),
            const SizedBox(height: AppConstants.spacingM),
            for (final resource in controller.recommendedResources.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                child: RecommendedLearningCard(
                  resource: resource,
                  onTap: () => _openResource(context, resource),
                ),
              ),
            const SizedBox(height: AppConstants.spacingXL),
          ],
          const SizedBox(height: AppConstants.spacingXXL),
        ],
      ),
    );
  }

  void _openCourse(BuildContext context, Course course) {
    Navigator.of(context).push(appPageRoute(CourseDetailScreen(course: course)));
  }

  void _openResource(BuildContext context, LearningResource resource) {
    _showResourcePlaceholder(context, resource);
  }

  void _showResourcePlaceholder(BuildContext context, LearningResource resource) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          resource.hasUrl
              ? 'Opening ${resource.title}…'
              : AppStrings.courseLinkPlaceholder,
        ),
      ),
    );
  }

  void _openCourseBrowser(BuildContext context) {
    Navigator.of(context).push(
      appPageRoute(
        _CourseBrowserScreen(
          searchController: _searchController,
          freeFilter: _freeFilter,
          levelFilter: _levelFilter,
        ),
      ),
    );
  }
}

class _CourseBrowserScreen extends StatefulWidget {
  const _CourseBrowserScreen({
    required this.searchController,
    required this.freeFilter,
    required this.levelFilter,
  });

  final TextEditingController searchController;
  final bool? freeFilter;
  final LearningLevel? levelFilter;

  @override
  State<_CourseBrowserScreen> createState() => _CourseBrowserScreenState();
}

class _CourseBrowserScreenState extends State<_CourseBrowserScreen> {
  late bool? _free;
  late LearningLevel? _level;

  @override
  void initState() {
    super.initState();
    _free = widget.freeFilter;
    _level = widget.levelFilter;
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final results = controller.searchCourses(
      query: widget.searchController.text,
      isFree: _free,
      level: _level,
    );

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.browseAllCourses)),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        children: [
          const SizedBox(height: AppConstants.spacingL),
          TextField(
            controller: widget.searchController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: AppStrings.searchCourses,
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          Wrap(
            spacing: AppConstants.spacingS,
            runSpacing: AppConstants.spacingS,
            children: [
              FilterChip(
                label: const Text(AppStrings.all),
                selected: _free == null,
                onSelected: (_) => setState(() => _free = null),
              ),
              FilterChip(
                label: const Text(AppStrings.free),
                selected: _free == true,
                onSelected: (_) => setState(() => _free = true),
              ),
              FilterChip(
                label: const Text(AppStrings.paid),
                selected: _free == false,
                onSelected: (_) => setState(() => _free = false),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingS),
          Wrap(
            spacing: AppConstants.spacingS,
            runSpacing: AppConstants.spacingS,
            children: [
              for (final level in LearningLevel.values)
                FilterChip(
                  label: Text(level.label),
                  selected: _level == level,
                  onSelected: (_) => setState(() {
                    _level = _level == level ? null : level;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          if (results.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppConstants.spacingXXL),
              child: Center(child: Text(AppStrings.noCoursesFound)),
            )
          else
            for (final course in results)
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
                child: CourseCard(
                  course: course,
                  onExplore: () => Navigator.of(context).push(
                    appPageRoute(CourseDetailScreen(course: course)),
                  ),
                ),
              ),
          const SizedBox(height: AppConstants.spacingXXL),
        ],
      ),
    );
  }
}

class _HubHeader extends StatelessWidget {
  const _HubHeader({this.dreamTitle});

  final String? dreamTitle;

  @override
  Widget build(BuildContext context) {
    final title = dreamTitle == null
        ? AppStrings.learnTitle
        : 'Learn to reach "$dreamTitle"';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: AppConstants.spacingS),
        Text(
          AppStrings.learnSubtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _NextModuleRow extends StatelessWidget {
  const _NextModuleRow({required this.moduleTitle, this.skill});

  final String moduleTitle;
  final String? skill;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const Icon(Icons.play_circle_outline, color: AppColors.primary),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  moduleTitle,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (skill != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Builds: $skill',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseSearchCard extends StatelessWidget {
  const _CourseSearchCard({
    required this.controllerText,
    required this.freeFilter,
    required this.levelFilter,
    required this.showAll,
    required this.onFreeChanged,
    required this.onLevelChanged,
  });

  final TextEditingController controllerText;
  final bool? freeFilter;
  final LearningLevel? levelFilter;
  final VoidCallback showAll;
  final ValueChanged<bool?> onFreeChanged;
  final ValueChanged<LearningLevel?> onLevelChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controllerText,
            onChanged: (_) {},
            decoration: const InputDecoration(
              hintText: AppStrings.searchCourses,
              prefixIcon: Icon(Icons.search),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          Wrap(
            spacing: AppConstants.spacingS,
            runSpacing: AppConstants.spacingS,
            children: [
              EducationCategoryChip(
                label: AppStrings.all,
                color: AppColors.primary,
                outlined: false,
              ),
              EducationCategoryChip(
                label: AppStrings.free,
                icon: Icons.lock_open,
                color: AppColors.success,
              ),
              EducationCategoryChip(
                label: AppStrings.paid,
                icon: Icons.lock_outline,
                color: AppColors.warning,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingM),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: showAll,
              icon: const Icon(Icons.view_list_outlined),
              label: const Text(AppStrings.browseAllCourses),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
