import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/responsive_ext.dart';
import '../../../core/utils/date_helper.dart';
import '../../../core/utils/pdf_generator.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../projects/providers/projects_provider.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/project_status.dart';

class ProjectDetailsScreen extends StatelessWidget {
  final String projectId;

  const ProjectDetailsScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final projectsState = context.watch<ProjectsProvider>();

    if (projectsState.isLoading && projectsState.projects.isEmpty) {
      return _buildSkeletonState(context);
    }

    final project = projectsState.projects.firstWhere(
      (p) => p.id == projectId,
      orElse: () => ProjectModel(
        id: '',
        name: '',
        district: '',
        authority: '',
        contractor: '',
        budget: 0,
        roadLength: 0,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 1),
        completionPercentage: 0,
        status: ProjectStatus.planning,
        delayDays: 0,
        stages: const [],
        materials: const [],
        recentActivities: const [],
      ),
    );

    if (project.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Project not found.')),
      );
    }

    return _buildDetailsScaffold(context, project);
  }

  Widget _buildSkeletonState(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loading details...')),
      body: const Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          children: [
            SkeletonLoader(width: double.infinity, height: 60),
            SizedBox(height: 16),
            SkeletonLoader(width: double.infinity, height: 180),
            SizedBox(height: 16),
            SkeletonLoader(width: double.infinity, height: 250),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsScaffold(BuildContext context, ProjectModel project) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/projects');
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              project.name,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              'ID: ${project.id} • ${project.district}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isDark
                    ? AppColors.darkTextMuted
                    : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton.icon(
            onPressed: () async {
              await Printing.layoutPdf(
                onLayout: (PdfPageFormat format) async =>
                    await PdfGenerator.generateProjectReport(project),
                name: 'Report_${project.id}',
              );
            },
            icon: const Icon(Icons.picture_as_pdf, size: 18),
            label: const Text('Export PDF'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentAmber,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (context.isDesktop) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          _buildCoreSpecsCard(context, project),
                          const SizedBox(height: 16),
                          _buildConstructionStagesCard(context, project),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          _buildMaterialsCard(context, project),
                          const SizedBox(height: 16),
                          _buildTimelineCard(context, project),
                        ],
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  _buildCoreSpecsCard(context, project),
                  const SizedBox(height: 16),
                  _buildConstructionStagesCard(context, project),
                  const SizedBox(height: 16),
                  _buildMaterialsCard(context, project),
                  const SizedBox(height: 16),
                  _buildTimelineCard(context, project),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCoreSpecsCard(BuildContext context, ProjectModel project) {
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Project Specifications',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton.filledTonal(
                  icon: const Icon(Icons.edit_note),
                  tooltip: 'Modify project state',
                  onPressed: () => _showStatusModifierDialog(context, project),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (project.delayDays > 0) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.statusDelayed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.statusDelayed.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning,
                      color: AppColors.statusDelayed,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'This project is currently flagged as delayed by ${project.delayDays} operational days. Target metrics and resources have been adjusted.',
                        style: const TextStyle(
                          color: AppColors.statusDelayed,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: context.isMobile ? 2 : 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: context.responsive(1.5, tablet: 1.8, desktop: 2.2),
              children: [
                _buildSpecItem(
                  context,
                  'Executing Authority',
                  project.authority,
                  Icons.account_balance,
                ),
                _buildSpecItem(
                  context,
                  'Contractor',
                  project.contractor,
                  Icons.business,
                ),
                _buildSpecItem(
                  context,
                  'District',
                  project.district,
                  Icons.map,
                ),
                _buildSpecItem(
                  context,
                  'Budget',
                  '\$${project.budget.toStringAsFixed(1)}M',
                  Icons.attach_money,
                ),
                _buildSpecItem(
                  context,
                  'Road Length',
                  '${project.roadLength} km',
                  Icons.straighten,
                ),
                _buildSpecItem(
                  context,
                  'Timeline',
                  '${DateHelper.formatShortDate(project.startDate)} - ${DateHelper.formatShortDate(project.endDate)}',
                  Icons.date_range,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primaryBlue.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.accentAmber, size: 16),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: isDark
                      ? AppColors.darkTextMuted
                      : AppColors.lightTextMuted,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConstructionStagesCard(
    BuildContext context,
    ProjectModel project,
  ) {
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
              'Construction Stages',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: project.stages.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final stage = project.stages[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          stage.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Row(
                          children: [
                            if (stage.isCompleted)
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.statusCompleted,
                                size: 14,
                              )
                            else
                              const Icon(
                                Icons.pending,
                                color: AppColors.accentAmber,
                                size: 14,
                              ),
                            const SizedBox(width: 4),
                            Text(
                              '${stage.progress.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: stage.progress / 100,
                      minHeight: 6,
                      backgroundColor:
                          Theme.of(context).brightness == Brightness.dark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                      color: stage.isCompleted
                          ? AppColors.statusCompleted
                          : AppColors.accentAmber,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialsCard(BuildContext context, ProjectModel project) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
              'Logistics & Materials Inventory',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
              ),
              itemCount: project.materials.length,
              itemBuilder: (context, index) {
                final mat = project.materials[index];
                IconData mIcon;
                switch (mat.name.toLowerCase()) {
                  case 'cement':
                    mIcon = Icons.corporate_fare;
                    break;
                  case 'asphalt':
                  case 'asphalt (polymer modified)':
                    mIcon = Icons.waves;
                    break;
                  case 'reinforcing steel':
                  case 'steel girders':
                  case 'steel rebars':
                    mIcon = Icons.grid_goldenratio;
                    break;
                  case 'machinery':
                    mIcon = Icons.handyman;
                    break;
                  default:
                    mIcon = Icons.category;
                }

                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBg : Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              mat.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(mIcon, color: AppColors.accentAmber, size: 16),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mat.quantity,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.chartTeal,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            mat.usage,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  fontSize: 10,
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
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

  Widget _buildTimelineCard(BuildContext context, ProjectModel project) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
              'Milestones & Activity Log',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            if (project.recentActivities.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Text(
                    'No historical logs registered for this project.',
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: project.recentActivities.length,
                itemBuilder: (context, index) {
                  final log = project.recentActivities[index];

                  Color bulletColor;
                  switch (log.category.toLowerCase()) {
                    case 'milestone':
                      bulletColor = AppColors.statusCompleted;
                      break;
                    case 'delay':
                      bulletColor = AppColors.statusDelayed;
                      break;
                    case 'inspection':
                      bulletColor = AppColors.statusFoundation;
                      break;
                    default:
                      bulletColor = AppColors.statusPlanning;
                  }

                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              decoration: BoxDecoration(
                                color: bulletColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            if (index != project.recentActivities.length - 1)
                              const Expanded(
                                child: VerticalDivider(
                                  width: 10,
                                  thickness: 1,
                                  color: AppColors.lightBorder,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      log.category.toUpperCase(),
                                      style: TextStyle(
                                        color: bulletColor,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      DateHelper.formatShortDate(log.timestamp),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            fontSize: 10,
                                            color: isDark
                                                ? AppColors.darkTextMuted
                                                : AppColors.lightTextMuted,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  log.description,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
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

  void _showStatusModifierDialog(BuildContext context, ProjectModel project) {
    ProjectStatus selectedStatus = project.status;
    int inputDelay = project.delayDays;
    final delayController = TextEditingController(text: '$inputDelay');

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Update Project Phase'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<ProjectStatus>(
                    initialValue: selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Construction Phase',
                    ),
                    items: ProjectStatus.values.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status.displayName),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          selectedStatus = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: delayController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Reported Delay Days',
                      hintText: 'Enter 0 if on schedule',
                    ),
                    onChanged: (val) {
                      inputDelay = int.tryParse(val) ?? 0;
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    context.read<ProjectsProvider>().updateProjectStatus(
                      project.id,
                      selectedStatus,
                      inputDelay,
                    );
                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Successfully updated project ${project.id} status.',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Update State'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
