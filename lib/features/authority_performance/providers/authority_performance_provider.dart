import 'package:flutter/material.dart';
import '../../../data/models/authority_model.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/project_status.dart';

enum AuthoritySortField {
  name,
  projectsCount,
  progress,
  successRate;
}

class AuthorityPerformanceProvider extends ChangeNotifier {
  AuthoritySortField _sortField = AuthoritySortField.progress;
  bool _sortAscending = false;

  AuthoritySortField get sortField => _sortField;
  bool get sortAscending => _sortAscending;

  void setSortField(AuthoritySortField field) {
    _sortField = field;
    notifyListeners();
  }

  void toggleSortAscending() {
    _sortAscending = !_sortAscending;
    notifyListeners();
  }

  void setSortAscending(bool val) {
    _sortAscending = val;
    notifyListeners();
  }

  List<AuthorityModel> calculateStatistics(List<ProjectModel> projects) {
    if (projects.isEmpty) return [];

    // Group projects by authority
    final Map<String, List<ProjectModel>> authGroups = {};
    for (var project in projects) {
      authGroups.putIfAbsent(project.authority, () => []).add(project);
    }

    final List<AuthorityModel> list = [];
    authGroups.forEach((authName, projectList) {
      final total = projectList.length;
      final completed = projectList.where((p) => p.status == ProjectStatus.completed).length;
      final sumProgress = projectList.map((p) => p.completionPercentage).reduce((a, b) => a + b);
      final averageProgress = sumProgress / total;
      final successRate = (completed / total) * 100;

      list.add(AuthorityModel(
        name: authName,
        totalProjects: total,
        completedProjects: completed,
        averageProgress: double.parse(averageProgress.toStringAsFixed(1)),
        successRate: double.parse(successRate.toStringAsFixed(1)),
      ));
    });

    // Sort
    list.sort((a, b) {
      int comparison;
      switch (_sortField) {
        case AuthoritySortField.name:
          comparison = a.name.compareTo(b.name);
          break;
        case AuthoritySortField.projectsCount:
          comparison = a.totalProjects.compareTo(b.totalProjects);
          break;
        case AuthoritySortField.successRate:
          comparison = a.successRate.compareTo(b.successRate);
          break;
        case AuthoritySortField.progress:
          comparison = a.averageProgress.compareTo(b.averageProgress);
      }
      return _sortAscending ? comparison : -comparison;
    });

    return list;
  }
}
