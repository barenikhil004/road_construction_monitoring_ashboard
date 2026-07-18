import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../projects/providers/projects_provider.dart';
import '../../../data/models/project_model.dart';

class CompareProjectsScreen extends StatefulWidget {
  const CompareProjectsScreen({super.key});

  @override
  State<CompareProjectsScreen> createState() => _CompareProjectsScreenState();
}

class _CompareProjectsScreenState extends State<CompareProjectsScreen> {
  String? _idA;
  String? _idB;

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
                'Project Comparison',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Select two road construction projects to compare schedules, progress, and budgets side-by-side',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextSecondary,
                    ),
              ),
              const SizedBox(height: 16),
              _buildSelectors(context, projectsState.projects),
              const SizedBox(height: 16),
              Expanded(
                child: _buildComparisonView(context, projectsState.projects),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectors(BuildContext context, List<ProjectModel> projects) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final dropdownItemsA = projects.where((p) => p.id != _idB).toList();
    final dropdownItemsB = projects.where((p) => p.id != _idA).toList();

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Primary Project',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _idA,
                    hint: const Text('Select Project A'),
                    isExpanded: true,
                    onChanged: (val) {
                      setState(() {
                        _idA = val;
                      });
                    },
                    items: dropdownItemsA.map((p) {
                      return DropdownMenuItem<String>(
                        value: p.id,
                        child: Text('${p.id}: ${p.name}', overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Comparison Project',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _idB,
                    hint: const Text('Select Project B'),
                    isExpanded: true,
                    onChanged: (val) {
                      setState(() {
                        _idB = val;
                      });
                    },
                    items: dropdownItemsB.map((p) {
                      return DropdownMenuItem<String>(
                        value: p.id,
                        child: Text('${p.id}: ${p.name}', overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildComparisonView(BuildContext context, List<ProjectModel> projects) {
    final projA = _idA != null ? projects.firstWhere((p) => p.id == _idA, orElse: () => projects.first) : null;
    final projB = _idB != null ? projects.firstWhere((p) => p.id == _idB, orElse: () => projects.first) : null;

    if (projA == null || projB == null || _idA == null || _idB == null) {
      return _buildEmptyCompareState(context);
    }

    return _buildComparisonContent(context, projA, projB);
  }

  Widget _buildEmptyCompareState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.compare, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Select Projects to Compare',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Choose two projects from the dropdowns above to display metrics.'),
        ],
      ),
    );
  }

  Widget _buildComparisonContent(BuildContext context, ProjectModel projA, ProjectModel projB) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Card(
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
              child: Table(
                border: const TableBorder(
                  horizontalInside: BorderSide(color: AppColors.lightBorder, width: 0.5),
                ),
                columnWidths: const {
                  0: FlexColumnWidth(1.2),
                  1: FlexColumnWidth(2),
                  2: FlexColumnWidth(2),
                },
                children: [
                  _buildTableHeader(context),
                  _buildCompareRow(context, 'Project Name', projA.name, projB.name),
                  _buildCompareRow(context, 'District', projA.district, projB.district),
                  _buildCompareRow(context, 'Contractor', projA.contractor, projB.contractor),
                  _buildCompareRow(context, 'Authority', projA.authority, projB.authority),
                  _buildCompareRow(
                    context,
                    'Operational Status',
                    projA.status.displayName,
                    projB.status.displayName,
                    boldValue: true,
                  ),
                  _buildCompareNumericRow(
                    context,
                    'Completion %',
                    projA.completionPercentage,
                    projB.completionPercentage,
                    format: (v) => '${v.toStringAsFixed(1)}%',
                    higherIsBetter: true,
                  ),
                  _buildCompareNumericRow(
                    context,
                    'Budget',
                    projA.budget,
                    projB.budget,
                    format: (v) => '\$${v.toStringAsFixed(1)}M',
                    higherIsBetter: false,
                  ),
                  _buildCompareNumericRow(
                    context,
                    'Road Length',
                    projA.roadLength,
                    projB.roadLength,
                    format: (v) => '${v.toStringAsFixed(1)} km',
                    higherIsBetter: true,
                  ),
                  _buildCompareNumericRow(
                    context,
                    'Delay Days',
                    projA.delayDays.toDouble(),
                    projB.delayDays.toDouble(),
                    format: (v) => '${v.toInt()} Days',
                    higherIsBetter: false,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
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
                    'Visual Progression Matchup',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  _buildProgressVisualizer(context, projA.name, projA.completionPercentage, AppColors.chartBlue),
                  const SizedBox(height: 16),
                  _buildProgressVisualizer(context, projB.name, projB.completionPercentage, AppColors.chartRose),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  TableRow _buildTableHeader(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold);
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text('Metric Spec', style: textStyle),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text('Project A Data', style: textStyle?.copyWith(color: AppColors.chartBlue)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text('Project B Data', style: textStyle?.copyWith(color: AppColors.chartRose)),
        ),
      ],
    );
  }

  TableRow _buildCompareRow(
    BuildContext context,
    String label,
    String valA,
    String valB, {
    bool boldValue = false,
  }) {
    final style = TextStyle(
      fontSize: 13,
      fontWeight: boldValue ? FontWeight.bold : FontWeight.normal,
    );

    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(valA, style: style),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(valB, style: style),
        ),
      ],
    );
  }

  TableRow _buildCompareNumericRow(
    BuildContext context,
    String label,
    double valA,
    double valB, {
    required String Function(double) format,
    required bool higherIsBetter,
  }) {
    final bool isABetter = higherIsBetter ? valA > valB : valA < valB;
    final bool isBBetter = higherIsBetter ? valB > valA : valB < valA;
    final bool isDraw = valA == valB;

    final baseStyle = const TextStyle(fontSize: 13);
    final highlightStyle = const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.bold,
      color: AppColors.statusCompleted,
    );

    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: (!isDraw && isABetter) ? AppColors.statusCompleted.withOpacity(0.08) : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(format(valA), style: (!isDraw && isABetter) ? highlightStyle : baseStyle),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: (!isDraw && isBBetter) ? AppColors.statusCompleted.withOpacity(0.08) : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(format(valB), style: (!isDraw && isBBetter) ? highlightStyle : baseStyle),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressVisualizer(
    BuildContext context,
    String name,
    double completion,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: completion / 100,
                minHeight: 12,
                backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkBorder
                    : AppColors.lightBorder,
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(width: 16),
            Text(
              '${completion.toStringAsFixed(1)}%',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      ],
    );
  }
}
