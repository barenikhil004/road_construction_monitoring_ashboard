import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/responsive_ext.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../projects/providers/projects_provider.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/project_status.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _touchedPieIndex = -1;

  @override
  Widget build(BuildContext context) {
    final projectsState = context.watch<ProjectsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Infrastructure Analytics',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Comprehensive chart metrics and performance distributions',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
                    ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<ProjectsProvider>().fetchProjects(forceRefresh: true),
                  child: _buildStateContent(context, projectsState),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStateContent(BuildContext context, ProjectsProvider state) {
    if (state.isLoading && state.projects.isEmpty) {
      return _buildLoadingState(context);
    }
    if (state.error != null && state.projects.isEmpty) {
      return Center(child: Text('Error loading charts: ${state.error}'));
    }
    return _buildChartsView(context, state.projects);
  }

  Widget _buildLoadingState(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        children: [
          SkeletonLoader(width: double.infinity, height: 250),
          SizedBox(height: 24),
          SkeletonLoader(width: double.infinity, height: 250),
        ],
      ),
    );
  }

  Widget _buildChartsView(BuildContext context, List<ProjectModel> projects) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (context.isDesktop) {
            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildStatusPieCard(context, projects)),
                    const SizedBox(width: 24),
                    Expanded(child: _buildAuthorityBarCard(context, projects)),
                  ],
                ),
                const SizedBox(height: 24),
                _buildCompletionLineCard(context, projects),
              ],
            );
          }

          return Column(
            children: [
              _buildStatusPieCard(context, projects),
              const SizedBox(height: 24),
              _buildAuthorityBarCard(context, projects),
              const SizedBox(height: 24),
              _buildCompletionLineCard(context, projects),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusPieCard(BuildContext context, List<ProjectModel> projects) {
    final Map<ProjectStatus, int> counts = {};
    for (var status in ProjectStatus.values) {
      counts[status] = 0;
    }
    for (var project in projects) {
      counts[project.status] = (counts[project.status] ?? 0) + 1;
    }

    final List<PieChartSectionData> sections = ProjectStatus.values.map((status) {
      final count = counts[status] ?? 0;
      final index = status.index;
      final isTouched = index == _touchedPieIndex;
      final radius = isTouched ? 55.0 : 45.0;
      final double fontSize = isTouched ? 16 : 12;

      return PieChartSectionData(
        color: status.color,
        value: count.toDouble(),
        title: count > 0 ? '$count' : '',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Projects Status Distribution',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 180,
                    child: PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback: (FlTouchEvent event, pieTouchResponse) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  pieTouchResponse == null ||
                                  pieTouchResponse.touchedSection == null) {
                                _touchedPieIndex = -1;
                                return;
                              }
                              _touchedPieIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                            });
                          },
                        ),
                        borderData: FlBorderData(show: false),
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: sections,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: ProjectStatus.values.map((status) {
                      final count = counts[status] ?? 0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: status.color,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${status.displayName} ($count)',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthorityBarCard(BuildContext context, List<ProjectModel> projects) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Map<String, List<ProjectModel>> groups = {};
    for (var p in projects) {
      groups.putIfAbsent(p.authority, () => []).add(p);
    }

    final List<MapEntry<String, double>> authProgressList = [];
    groups.forEach((name, list) {
      final double progress = list.map((p) => p.completionPercentage).reduce((a, b) => a + b) / list.length;
      authProgressList.add(MapEntry(name, progress));
    });

    final barGroups = List.generate(authProgressList.length, (index) {
      final progress = authProgressList[index].value;
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: progress,
            color: AppColors.chartTeal,
            width: 16,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
          )
        ],
      );
    });

    String getAbbrev(String name) {
      if (name.contains('NHAI')) return 'NHAI';
      if (name.contains('PWD')) return 'PWD';
      if (name.contains('BRO')) return 'BRO';
      if (name.contains('Urban')) return 'UDA';
      if (name.contains('Rural')) return 'RRDA';
      if (name.contains('Expressway')) return 'EIC';
      return name.substring(0, 4).toUpperCase();
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Authority Progress Comparison',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 100,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => isDark ? AppColors.darkSurface : Colors.white,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final authFullName = authProgressList[group.x].key;
                        return BarTooltipItem(
                          '$authFullName\nProgress: ${rod.toY.toStringAsFixed(1)}%',
                          TextStyle(
                            color: isDark ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx >= 0 && idx < authProgressList.length) {
                            return SideTitleWidget(
                              axisSide: meta.axisSide,
                              child: Text(
                                getAbbrev(authProgressList[idx].key),
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${value.toInt()}%',
                            style: const TextStyle(fontSize: 9),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      strokeWidth: 0.8,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: barGroups,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionLineCard(BuildContext context, List<ProjectModel> projects) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Map<int, int> completions = {0: 0, 1: 0, 2: 1, 3: 0, 4: 0, 5: 1};
    
    for (var project in projects) {
      if (project.status == ProjectStatus.completed) {
        final year = project.endDate.year;
        final month = project.endDate.month;
        if (year == 2026 && month <= 6) {
          completions[month - 1] = (completions[month - 1] ?? 0) + 1;
        }
      }
    }

    final spots = completions.entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.toDouble());
    }).toList();

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Monthly Project Completions Trend (2026)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (val) => FlLine(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      strokeWidth: 0.8,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                          final idx = value.toInt();
                          if (idx >= 0 && idx < months.length) {
                            return SideTitleWidget(
                              axisSide: meta.axisSide,
                              child: Text(
                                months[idx],
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${value.toInt()}',
                            style: const TextStyle(fontSize: 9),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  maxY: 3,
                  minY: 0,
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: AppColors.accentAmber,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.accentAmber.withOpacity(0.12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
