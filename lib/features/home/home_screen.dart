import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_transitions.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/dream_card.dart';
import '../../core/widgets/dream_scope.dart';
import '../../core/widgets/section_header.dart';
import '../../models/dream.dart';
import '../dreams/dream_detail_screen.dart';
import '../dreams/record_dream_screen.dart';

/// The home dashboard showing a greeting, a hero dream-entry card and the
/// most recent dreams.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigateToTab});

  /// Callback to switch the active bottom-navigation tab.
  final ValueChanged<int> onNavigateToTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _dreamsTabIndex = 1;
  static const int _profileTabIndex = 3;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppStrings.greetingMorning;
    if (hour < 18) return AppStrings.greetingAfternoon;
    return AppStrings.greetingEvening;
  }

  Future<void> _record() async {
    await Navigator.of(context).push(fadePageRoute(const RecordDreamScreen()));
  }

  void _openDream(Dream dream) {
    Navigator.of(context)
        .push(fadePageRoute(DreamDetailScreen(dreamId: dream.id)));
  }

  @override
  Widget build(BuildContext context) {
    final controller = DreamScope.of(context);
    final analysisController = DreamScope.analysisOf(context);
    final recent = controller.dreams.length > 3
        ? controller.dreams.sublist(0, 3)
        : controller.dreams;

    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.screenPaddingH,
              AppConstants.spacingXL,
              AppConstants.screenPaddingH,
              AppConstants.spacingXL,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildHeader(),
                const SizedBox(height: AppConstants.spacingXL),
                _buildHeroCard(),
                const SizedBox(height: AppConstants.spacingXXL),
                SectionHeader(
                  title: AppStrings.recentDreams,
                  actionText: AppStrings.seeAll,
                  onAction: () => widget.onNavigateToTab(_dreamsTabIndex),
                ),
                const SizedBox(height: AppConstants.spacingM),
                if (controller.hasLoaded && recent.isEmpty)
                  const _HomeEmptyState()
                else if (recent.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  )
                else
                  for (final dream in recent)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppConstants.spacingM,
                      ),
                      child: DreamCard(
                        dream: dream,
                        analyzed: analysisController.hasAnalysis(dream.id),
                        onTap: () => _openDream(dream),
                      ),
                    ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_greeting${AppStrings.greetingPrefix}',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: AppColors.textSecondary, fontSize: 16),
              ),
              const SizedBox(height: 2),
              Text(
                AppConstants.defaultUserName,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppConstants.spacingS),
              Text(
                AppStrings.homePrompt,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppConstants.spacingL),
        _ProfileButton(onTap: () => widget.onNavigateToTab(_profileTabIndex)),
      ],
    );
  }

  Widget _buildHeroCard() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _StarFieldPainter()),
          ),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.nights_stay_rounded,
                  color: Colors.white.withValues(alpha: 0.9),
                  size: 32,
                ),
                const SizedBox(height: AppConstants.spacingL),
                Text(
                  AppStrings.captureDream,
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(color: Colors.white, fontSize: 24),
                ),
                const SizedBox(height: AppConstants.spacingS),
                Text(
                  AppStrings.captureDreamBody,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXL),
                AppButton(
                  label: AppStrings.recordDream,
                  icon: Icons.mic_none,
                  onPressed: _record,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeEmptyState extends StatelessWidget {
  const _HomeEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.bedtime_outlined,
            color: AppColors.textMuted,
            size: 36,
          ),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            AppStrings.homeEmptyTitle,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.homeEmptyBody,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _StarFieldPainter extends CustomPainter {
  const _StarFieldPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.55);
    const stars = [
      Offset(60, 30),
      Offset(140, 20),
      Offset(220, 46),
      Offset(300, 28),
      Offset(80, 140),
      Offset(250, 120),
      Offset(320, 90),
      Offset(30, 90),
    ];
    for (final star in stars) {
      canvas.drawCircle(star, 1.6, starPaint);
    }

    final glow = Paint()
      ..shader =
          const RadialGradient(colors: [Color(0x55FFFFFF), Color(0x00FFFFFF)])
              .createShader(
                Rect.fromCircle(center: const Offset(330, 40), radius: 60),
              );
    canvas.drawCircle(const Offset(330, 40), 55, glow);

    final moon = Paint()..color = Colors.white.withValues(alpha: 0.92);
    canvas.drawCircle(const Offset(340, 70), 22, moon);
    final crater = Paint()..color = AppColors.primary.withValues(alpha: 0.5);
    canvas.drawCircle(const Offset(348, 64), 4, crater);
    canvas.drawCircle(const Offset(334, 78), 3, crater);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ProfileButton extends StatelessWidget {
  const _ProfileButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Open profile',
      button: true,
      child: Material(
        color: AppColors.surface,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const Padding(
            padding: EdgeInsets.all(9),
            child: Icon(Icons.person_outline, color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}
