import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/responsive_ext.dart';
import '../../../core/utils/date_helper.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../projects/providers/projects_provider.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/project_status.dart';
import '../../../data/models/project_activity.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final projectsProviderState = context.watch<ProjectsProvider>();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => context.read<ProjectsProvider>().fetchProjects(forceRefresh: true),
        child: _buildStateContent(context, projectsProviderState),
      ),
    );
  }

  Widget _buildStateContent(BuildContext context, ProjectsProvider state) {
    if (state.isLoading && state.projects.isEmpty) {
      return _buildSkeletonLoading(context);
    }
    if (state.error != null && state.projects.isEmpty) {
      return _buildErrorState(context, state.error!);
    }
    return _buildDashboardContent(context, state.projects);
  }

  Widget _buildSkeletonLoading(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: ListView(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonLoader(width: context.responsive(150.0, tablet: 250.0)!, height: 32),
              const SkeletonLoader(width: 120, height: 40),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 800;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: isWide ? 4 : 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.5,
                children: List.generate(4, (_) => const SkeletonLoader(width: double.infinity, height: 100)),
              );
            },
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: context.isMobile ? 1 : 2,
                child: const SkeletonLoader(width: double.infinity, height: 250),
              ),
              if (!context.isMobile) ...[
                const SizedBox(width: 16),
                const Expanded(
                  flex: 1,
                  child: SkeletonLoader(width: double.infinity, height: 250),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppColors.statusDelayed, size: 64),
            const SizedBox(height: 16),
            Text(
              'Failed to load dashboard data',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.statusDelayed),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.read<ProjectsProvider>().fetchProjects(forceRefresh: true),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardContent(BuildContext context, List<ProjectModel> projects) {
    final total = projects.length;
    final completed = projects.where((p) => p.status == ProjectStatus.completed).length;
    final underProgress = projects.where((p) => [
          ProjectStatus.foundation,
          ProjectStatus.laying,
          ProjectStatus.finishing
        ].contains(p.status)).length;
    final delayed = projects.where((p) => p.status == ProjectStatus.delayed).length;

    final double averageProgress = total > 0
        ? projects.map((p) => p.completionPercentage).reduce((a, b) => a + b) / total
        : 0;

    final double totalBudget = projects.fold<double>(0.0, (sum, p) => sum + p.budget);
    final double totalLength = projects.fold<double>(0.0, (sum, p) => sum + p.roadLength);

    final List<Map<String, dynamic>> allActivities = [];
    for (var project in projects) {
      for (var activity in project.recentActivities) {
        allActivities.add({
          'activity': activity,
          'projectName': project.name,
          'projectId': project.id,
        });
      }
    }
    allActivities.sort((a, b) {
      final actA = a['activity'] as ProjectActivity;
      final actB = b['activity'] as ProjectActivity;
      return actB.timestamp.compareTo(actA.timestamp);
    });

    final recentActivities = allActivities.take(5).toList();

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 16,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Infrastructure Overview',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.accentAmber),
                        const SizedBox(width: 6),
                        Text(
                          DateHelper.formatFullDate(DateTime.now()),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? AppColors.darkTextMuted
                                    : AppColors.lightTextSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () => context.read<ProjectsProvider>().fetchProjects(forceRefresh: true),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Refresh Feed'),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => context.read<ProjectsProvider>().fetchProjects(forceRefresh: true),
                  icon: const Icon(Icons.sync_outlined, size: 18),
                  label: const Text('Sync Operations'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentAmber,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildKPIGrid(context, total, completed, underProgress, delayed),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                if (context.isDesktop) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          children: [
                            _buildOverallProgressCard(
                              context,
                              averageProgress,
                              completed,
                              total,
                              totalBudget,
                              totalLength,
                            ),
                            const SizedBox(height: 16),
                            _buildAuthoritiesSummary(context, projects),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: _buildRecentActivitiesTimeline(context, recentActivities),
                      ),
                    ],
                  );
                }

                return Column(
                  children: [
                    _buildOverallProgressCard(
                      context,
                      averageProgress,
                      completed,
                      total,
                      totalBudget,
                      totalLength,
                    ),
                    const SizedBox(height: 16),
                    _buildAuthoritiesSummary(context, projects),
                    const SizedBox(height: 16),
                    _buildRecentActivitiesTimeline(context, recentActivities),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKPIGrid(
    BuildContext context,
    int total,
    int completed,
    int underProgress,
    int delayed,
  ) {
    final double compPercent = total > 0 ? (completed / total) * 100 : 0;
    final double progPercent = total > 0 ? (underProgress / total) * 100 : 0;
    final double delayPercent = total > 0 ? (delayed / total) * 100 : 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = context.responsive(2, tablet: 2, desktop: 4);
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: cols,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: context.responsive(1.0, tablet: 1.2, desktop: 1.4),
          children: [
            _buildKPICard(
              context: context,
              title: 'TOTAL PROJECTS',
              value: '$total',
              subtitle: 'Active Monitor',
              icon: Icons.assignment_outlined,
              color: AppColors.chartBlue,
              trend: 'All Districts',
              isPositive: true,
            ),
            _buildKPICard(
              context: context,
              title: 'COMPLETED',
              value: '$completed',
              subtitle: '${compPercent.toStringAsFixed(1)}% of total',
              icon: Icons.check_circle_outline,
              color: AppColors.statusCompleted,
              trend: '+2 this month',
              isPositive: true,
            ),
            _buildKPICard(
              context: context,
              title: 'IN PROGRESS',
              value: '$underProgress',
              subtitle: '${progPercent.toStringAsFixed(1)}% of total',
              icon: Icons.pending_actions_outlined,
              color: AppColors.statusLaying,
              trend: '+1 new start',
              isPositive: true,
            ),
            _buildKPICard(
              context: context,
              title: 'DELAYED PROJECTS',
              value: '$delayed',
              subtitle: '${delayPercent.toStringAsFixed(1)}% of total',
              icon: Icons.warning_amber_outlined,
              color: AppColors.statusDelayed,
              trend: '-2 from last wk',
              isPositive: false,
            ),
          ],
        );
      },
    );
  }

  Widget _buildKPICard({
    required BuildContext context,
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String trend,
    required bool isPositive,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          // Left status strip
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: 5,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 12.0, 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                              fontSize: 11,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: color, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: context.responsive(26.0, tablet: 30.0)!,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: (isPositive ? AppColors.statusCompleted : AppColors.statusDelayed).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isPositive ? Icons.trending_up : Icons.trending_down,
                            color: isPositive ? AppColors.statusCompleted : AppColors.statusDelayed,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            trend,
                            style: TextStyle(
                              color: isPositive ? AppColors.statusCompleted : AppColors.statusDelayed,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallProgressCard(
    BuildContext context,
    double averageProgress,
    int completed,
    int total,
    double totalBudget,
    double totalLength,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final content = LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        final progressRing = TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: averageProgress / 100),
          duration: const Duration(seconds: 1),
          builder: (context, value, child) {
            return SizedBox(
              width: 120,
              height: 120,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: value,
                    strokeWidth: 12,
                    backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    color: AppColors.accentAmber,
                    strokeCap: StrokeCap.round,
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${(value * 100).toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                        ),
                        Text(
                          'Average',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );

        final statsContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Milestones & Active Inventory',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            // Metrics Row
            LayoutBuilder(
              builder: (context, boxConstraints) {
                final useVerticalStats = boxConstraints.maxWidth < 480;
                
                final statWidgets = [
                  _buildMiniStatItem(
                    context: context,
                    icon: Icons.monetization_on_outlined,
                    iconColor: AppColors.chartBlue,
                    value: '\$${totalBudget.toStringAsFixed(1)}M',
                    label: 'Total Budget',
                  ),
                  _buildMiniStatItem(
                    context: context,
                    icon: Icons.add_road_outlined,
                    iconColor: AppColors.chartTeal,
                    value: '${totalLength.toStringAsFixed(1)} km',
                    label: 'Monitored Roads',
                  ),
                  _buildMiniStatItem(
                    context: context,
                    icon: Icons.task_alt_outlined,
                    iconColor: AppColors.statusCompleted,
                    value: '$completed / $total',
                    label: 'Milestones',
                  ),
                ];

                if (useVerticalStats) {
                  return Column(
                    children: statWidgets.map((w) => Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: w,
                    )).toList(),
                  );
                } else {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: statWidgets.map((w) => Expanded(child: w)).toList(),
                  );
                }
              },
            ),
            const SizedBox(height: 16),
            // Progress Bar representing overall completed ratio
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Completed Milestones Ratio',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      '$completed Completed',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: AppColors.statusCompleted,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: total > 0 ? completed / total : 0,
                    minHeight: 8,
                    backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    color: AppColors.statusCompleted,
                  ),
                ),
              ],
            ),
          ],
        );

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0, top: 8.0),
                child: progressRing,
              ),
              Expanded(
                child: statsContent,
              ),
            ],
          );
        } else {
          return Column(
            children: [
              Center(child: progressRing),
              const SizedBox(height: 16),
              statsContent,
            ],
          );
        }
      },
    );

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aggregate Operations Progress',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Overall performance, coverage distance, and budget allocation',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
                  ),
            ),
            const SizedBox(height: 24),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStatItem({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthoritiesSummary(BuildContext context, List<ProjectModel> projects) {
    final Map<String, List<ProjectModel>> authGroups = {};
    for (var project in projects) {
      authGroups.putIfAbsent(project.authority, () => []).add(project);
    }

    final List<Map<String, dynamic>> authorityStats = [];
    authGroups.forEach((name, list) {
      final double avgProgress = list.map((p) => p.completionPercentage).reduce((a, b) => a + b) / list.length;
      authorityStats.add({
        'name': name,
        'count': list.length,
        'progress': avgProgress,
      });
    });

    authorityStats.sort((a, b) => (b['progress'] as double).compareTo(a['progress'] as double));
    final topAuthorities = authorityStats.take(3).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Authority Operations Index',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Top performing development boards',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    context.go('/dashboard/authorities');
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.accentAmber,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Leaderboard', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      SizedBox(width: 4),
                      Icon(Icons.chevron_right, size: 16),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: topAuthorities.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final auth = topAuthorities[index];
                final name = auth['name'] as String;
                final count = auth['count'] as int;
                final progress = auth['progress'] as double;

                // Color based on performance progress
                final progressColor = progress >= 75
                    ? AppColors.statusCompleted
                    : (progress >= 45 ? AppColors.accentAmber : AppColors.statusDelayed);

                // Small Rank Badge
                final rankColor = index == 0
                    ? const Color(0xFFF59E0B) // Gold
                    : (index == 1
                        ? const Color(0xFF94A3B8) // Silver
                        : const Color(0xFFB45309)); // Bronze

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkBg.withValues(alpha: 0.4)
                        : AppColors.lightBg.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Rank number badge
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: rankColor.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                          border: Border.all(color: rankColor, width: 1.5),
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: rankColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkBorder
                                        : AppColors.lightBorder,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    "$count Project${count > 1 ? 's' : ''}",
                                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(3),
                                    child: LinearProgressIndicator(
                                      value: progress / 100,
                                      minHeight: 6,
                                      backgroundColor: isDark
                                          ? AppColors.darkBorder
                                          : AppColors.lightBorder,
                                      color: progressColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                SizedBox(
                                  width: 40,
                                  child: Text(
                                    '${progress.toStringAsFixed(1)}%',
                                    textAlign: TextAlign.end,
                                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: progressColor,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivitiesTimeline(
    BuildContext context,
    List<Map<String, dynamic>> activities,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Operations Logs',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Real-time updates across sectors',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
                  ),
            ),
            const SizedBox(height: 16),
            if (activities.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text('No recent activities reported.'),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: activities.length,
                itemBuilder: (context, index) {
                  final data = activities[index];
                  final activity = data['activity'] as ProjectActivity;
                  final projectName = data['projectName'] as String;
                  final projectId = data['projectId'] as String;

                  Color indicatorColor;
                  IconData iconData;
                  String categoryName;

                  switch (activity.category.toLowerCase()) {
                    case 'milestone':
                      indicatorColor = AppColors.statusCompleted;
                      iconData = Icons.check_circle_outlined;
                      categoryName = 'Milestone';
                      break;
                    case 'delay':
                      indicatorColor = AppColors.statusDelayed;
                      iconData = Icons.error_outline;
                      categoryName = 'Delay';
                      break;
                    case 'inspection':
                      indicatorColor = AppColors.statusFoundation;
                      iconData = Icons.find_in_page_outlined;
                      categoryName = 'Inspection';
                      break;
                    default:
                      indicatorColor = AppColors.statusPlanning;
                      iconData = Icons.engineering_outlined;
                      categoryName = 'Operation';
                  }

                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Timeline Column (Node + Vertical line)
                        Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: indicatorColor.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                                border: Border.all(color: indicatorColor.withValues(alpha: 0.5), width: 1.5),
                              ),
                              child: Icon(iconData, color: indicatorColor, size: 14),
                            ),
                            if (index != activities.length - 1)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        // Log Content Card
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkBg.withValues(alpha: 0.4)
                                    : AppColors.lightBg.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                  width: 0.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Clickable Project Chip Link
                                      Flexible(
                                        child: InkWell(
                                          onTap: () {
                                            context.go('/projects/$projectId');
                                          },
                                          borderRadius: BorderRadius.circular(6),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: AppColors.accentAmber.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              projectName,
                                              style: const TextStyle(
                                                color: AppColors.accentAmber,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Log Timestamp
                                      Text(
                                        DateHelper.formatTimeAgo(activity.timestamp),
                                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  // Log Description
                                  Text(
                                    activity.description,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  // Small Category Pill
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: indicatorColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      categoryName.toUpperCase(),
                                      style: TextStyle(
                                        color: indicatorColor,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
