import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/responsive_ext.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/project_status.dart';
import '../providers/projects_filter_provider.dart';
import '../providers/projects_provider.dart';

class ProjectsScreen extends StatefulWidget {
  final String? initialAuthority;

  const ProjectsScreen({super.key, this.initialAuthority});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialAuthority != null) {
        context.read<ProjectsFilterProvider>().setSelectedAuthority(widget.initialAuthority!);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      context.read<ProjectsFilterProvider>().setSearchQuery(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final projectsState = context.watch<ProjectsProvider>();
    final filterState = context.watch<ProjectsFilterProvider>();

    final filteredProjects = filterState.getFilteredProjects(projectsState.projects);
    final uniqueDistricts = filterState.getUniqueDistricts(projectsState.projects);
    final uniqueAuthorities = filterState.getUniqueAuthorities(projectsState.projects);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Projects Directory',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
              ),
              const SizedBox(height: 16),
              _buildFilterPanel(context, filterState, uniqueDistricts, uniqueAuthorities),
              const SizedBox(height: 16),
              _buildSortRow(context, filterState),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<ProjectsProvider>().fetchProjects(forceRefresh: true),
                  child: _buildStateContent(context, projectsState, filteredProjects),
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
    List<ProjectModel> filteredList,
  ) {
    if (state.isLoading && state.projects.isEmpty) {
      return _buildGridLoading(context);
    }
    if (state.error != null && state.projects.isEmpty) {
      return _buildErrorState(state.error!);
    }
    if (filteredList.isEmpty) {
      return _buildEmptyState(context);
    }
    return _buildProjectsGrid(context, filteredList);
  }

  Widget _buildFilterPanel(
    BuildContext context,
    ProjectsFilterProvider filter,
    List<String> districts,
    List<String> authorities,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 800;

        final searchField = TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          decoration: InputDecoration(
            hintText: 'Search project name, ID, contractor...',
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      context.read<ProjectsFilterProvider>().setSearchQuery('');
                      setState(() {});
                    },
                  )
                : null,
            filled: true,
            fillColor: isDark ? AppColors.darkSurface : Colors.grey[100],
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
          ),
        );

        final filters = [
          Expanded(
            child: _buildDropdown(
              context: context,
              label: 'District',
              value: filter.selectedDistrict,
              items: districts,
              onChanged: (val) {
                if (val != null) {
                  context.read<ProjectsFilterProvider>().setSelectedDistrict(val);
                }
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildDropdown(
              context: context,
              label: 'Authority',
              value: filter.selectedAuthority,
              items: authorities,
              onChanged: (val) {
                if (val != null) {
                  context.read<ProjectsFilterProvider>().setSelectedAuthority(val);
                }
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildDropdown(
              context: context,
              label: 'Status',
              value: filter.selectedStatus,
              items: ['All', ...ProjectStatus.values.map((e) => e.name)],
              onChanged: (val) {
                if (val != null) {
                  context.read<ProjectsFilterProvider>().setSelectedStatus(val);
                }
              },
              itemBuilder: (context, item) {
                if (item == 'All') return const Text('All Statuses');
                return Text(ProjectStatus.values.byName(item).displayName);
              },
            ),
          ),
        ];

        if (isWide) {
          return Row(
            children: [
              Expanded(flex: 2, child: searchField),
              const SizedBox(width: 16),
              Expanded(
                flex: 3,
                child: Row(children: filters),
              ),
            ],
          );
        }

        return Column(
          children: [
            searchField,
            const SizedBox(height: 12),
            Row(children: filters),
          ],
        );
      },
    );
  }

  Widget _buildDropdown<T>({
    required BuildContext context,
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    Widget Function(BuildContext, String)? itemBuilder,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
          onChanged: onChanged,
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: itemBuilder != null
                  ? itemBuilder(context, item)
                  : Text(item, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSortRow(BuildContext context, ProjectsFilterProvider filter) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sortChips = [
      _SortChip(
        label: 'Name',
        sortKey: 'name',
        activeKey: filter.sortBy,
        ascending: filter.sortAscending,
        onTap: () => context.read<ProjectsFilterProvider>().setSortBy('name'),
      ),
      _SortChip(
        label: 'Progress',
        sortKey: 'completion',
        activeKey: filter.sortBy,
        ascending: filter.sortAscending,
        onTap: () => context.read<ProjectsFilterProvider>().setSortBy('completion'),
      ),
      _SortChip(
        label: 'Budget',
        sortKey: 'budget',
        activeKey: filter.sortBy,
        ascending: filter.sortAscending,
        onTap: () => context.read<ProjectsFilterProvider>().setSortBy('budget'),
      ),
      _SortChip(
        label: 'Start Date',
        sortKey: 'date',
        activeKey: filter.sortBy,
        ascending: filter.sortAscending,
        onTap: () => context.read<ProjectsFilterProvider>().setSortBy('date'),
      ),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Text(
                  'Sort by: ',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(width: 8),
                ...sortChips.map((chip) => Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: chip,
                    )),
              ],
            ),
          ),
        ),
        if (filter.searchQuery.isNotEmpty ||
            filter.selectedDistrict != 'All' ||
            filter.selectedAuthority != 'All' ||
            filter.selectedStatus != 'All')
          TextButton.icon(
            onPressed: () {
              _searchController.clear();
              context.read<ProjectsFilterProvider>().reset();
              setState(() {});
            },
            icon: const Icon(Icons.refresh, size: 14, color: AppColors.statusDelayed),
            label: const Text(
              'Reset Filters',
              style: TextStyle(color: AppColors.statusDelayed, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildGridLoading(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = context.responsive(1, tablet: 2, desktop: 3);
        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.4,
          ),
          itemCount: 6,
          itemBuilder: (context, index) => const SkeletonLoader(width: double.infinity, height: 180),
        );
      },
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: AppColors.statusDelayed, size: 48),
          const SizedBox(height: 12),
          Text('Error loading projects: $error'),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No Projects Found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Try adjusting your search query or filter options'),
        ],
      ),
    );
  }

  Widget _buildProjectsGrid(BuildContext context, List<ProjectModel> projects) {
    final cols = context.responsive(1, tablet: 2, desktop: 3);

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.25,
      ),
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final project = projects[index];
        return _ProjectCard(project: project);
      },
    );
  }
}

class _SortChip extends StatelessWidget {
  final String label;
  final String sortKey;
  final String activeKey;
  final bool ascending;
  final VoidCallback onTap;

  const _SortChip({
    required this.label,
    required this.sortKey,
    required this.activeKey,
    required this.ascending,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = sortKey == activeKey;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (isActive) ...[
            const SizedBox(width: 4),
            Icon(
              ascending ? Icons.arrow_upward : Icons.arrow_downward,
              size: 14,
            ),
          ]
        ],
      ),
      selected: isActive,
      onSelected: (_) => onTap(),
      labelStyle: TextStyle(
        color: isActive
            ? Colors.white
            : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
        fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      selectedColor: AppColors.primaryBlue,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.grey[200],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final ProjectModel project;

  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  project.id,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.accentAmber,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: project.status.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    project.status.displayName,
                    style: TextStyle(
                      color: project.status.color,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Contractor: ${project.contractor}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'District: ${project.district}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Completion Progress',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontSize: 11,
                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
                          ),
                    ),
                    Text(
                      '${project.completionPercentage.toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: project.completionPercentage / 100),
                  duration: const Duration(milliseconds: 800),
                  builder: (context, value, child) {
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                      backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      color: project.status == ProjectStatus.delayed
                          ? AppColors.statusDelayed
                          : AppColors.statusCompleted,
                      borderRadius: BorderRadius.circular(3),
                    );
                  },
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
                      '\$${project.budget.toStringAsFixed(1)}M',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      '${project.roadLength} km',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                          ),
                    ),
                  ],
                ),
                if (project.delayDays > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.statusDelayed.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, size: 12, color: AppColors.statusDelayed),
                        const SizedBox(width: 4),
                        Text(
                          '+${project.delayDays}d Delay',
                          style: const TextStyle(
                            color: AppColors.statusDelayed,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                IconButton.filledTonal(
                  onPressed: () {
                    context.go('/projects/${project.id}');
                  },
                  icon: const Icon(Icons.arrow_forward),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue.withOpacity(0.08),
                    foregroundColor: AppColors.primaryBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
