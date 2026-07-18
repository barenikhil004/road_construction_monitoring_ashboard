import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/responsive_ext.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../providers/authority_performance_provider.dart';
import '../../projects/providers/projects_provider.dart';
import '../../../data/models/authority_model.dart';

class AuthorityPerformanceScreen extends StatelessWidget {
  const AuthorityPerformanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final projectsState = context.watch<ProjectsProvider>();
    final performanceProvider = context.watch<AuthorityPerformanceProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final authorities = performanceProvider.calculateStatistics(projectsState.projects);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/dashboard');
            }
          },
        ),
        title: const Text('Authority Performance Leaderboard'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Operational Metrics by Authority',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Performance ratings, completion rates, and average progress tracking for all 6 active government bodies.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
                    ),
              ),
              const SizedBox(height: 20),
              _buildSortingBar(context, performanceProvider),
              const SizedBox(height: 20),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<ProjectsProvider>().fetchProjects(forceRefresh: true),
                  child: _buildStateContent(context, projectsState, authorities),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStateContent(
    BuildContext context,
    ProjectsProvider state,
    List<AuthorityModel> list,
  ) {
    if (state.isLoading && state.projects.isEmpty) {
      return _buildGridLoading(context);
    }
    if (list.isEmpty) {
      return const Center(child: Text('No authorities performance logs found.'));
    }
    return _buildLeaderboardGrid(context, list);
  }

  Widget _buildSortingBar(
    BuildContext context,
    AuthorityPerformanceProvider provider,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeField = provider.sortField;
    final ascending = provider.sortAscending;

    final sortOptions = [
      _SortOption(label: 'Avg Progress', field: AuthoritySortField.progress),
      _SortOption(label: 'Success Rate', field: AuthoritySortField.successRate),
      _SortOption(label: 'Projects count', field: AuthoritySortField.projectsCount),
      _SortOption(label: 'Name', field: AuthoritySortField.name),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Text(
            'Sort: ',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(width: 8),
          ...sortOptions.map((opt) {
            final isActive = opt.field == activeField;
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(opt.label),
                    if (isActive) ...[
                      const SizedBox(width: 4),
                      Icon(
                        ascending ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 12,
                      ),
                    ]
                  ],
                ),
                selected: isActive,
                onSelected: (_) {
                  if (isActive) {
                    context.read<AuthorityPerformanceProvider>().setSortAscending(!ascending);
                  } else {
                    context.read<AuthorityPerformanceProvider>().setSortField(opt.field);
                    context.read<AuthorityPerformanceProvider>().setSortAscending(false);
                  }
                },
                selectedColor: AppColors.primaryBlue,
                backgroundColor: isDark ? AppColors.darkSurface : Colors.grey[200],
                labelStyle: TextStyle(
                  color: isActive
                      ? Colors.white
                      : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildGridLoading(BuildContext context) {
    final cols = context.responsive(1, tablet: 2, desktop: 2);
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.8,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => const SkeletonLoader(width: double.infinity, height: 150),
    );
  }

  Widget _buildLeaderboardGrid(BuildContext context, List<AuthorityModel> authorities) {
    final cols = context.responsive(1, tablet: 2, desktop: 2);

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.7,
      ),
      itemCount: authorities.length,
      itemBuilder: (context, index) {
        final auth = authorities[index];
        return _AuthorityCard(authority: auth, rank: index + 1);
      },
    );
  }
}

class _SortOption {
  final String label;
  final AuthoritySortField field;

  _SortOption({required this.label, required this.field});
}

class _AuthorityCard extends StatelessWidget {
  final AuthorityModel authority;
  final int rank;

  const _AuthorityCard({required this.authority, required this.rank});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          context.go('/projects?authority=${Uri.encodeComponent(authority.name)}');
        },
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accentAmber.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '#$rank',
                      style: const TextStyle(
                        color: AppColors.accentAmber,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      authority.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Projects',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                              fontSize: 10,
                            ),
                      ),
                      Text(
                        '${authority.totalProjects}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Completed',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                              fontSize: 10,
                            ),
                      ),
                      Text(
                        '${authority.completedProjects}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      SizedBox(
                        width: 38,
                        height: 38,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: authority.successRate / 100,
                              strokeWidth: 4,
                              backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                              color: AppColors.statusCompleted,
                            ),
                            Center(
                              child: Text(
                                '${authority.successRate.toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Success Rate',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                              fontSize: 9,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Average Progress Index',
                        style: TextStyle(color: secondaryText, fontSize: 11),
                      ),
                      Text(
                        '${authority.averageProgress.toStringAsFixed(1)}%',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: authority.averageProgress / 100,
                    minHeight: 6,
                    backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    color: AppColors.chartTeal,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
