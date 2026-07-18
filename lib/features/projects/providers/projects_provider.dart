import 'package:flutter/material.dart';
import '../../../data/models/project_model.dart';
import '../../../data/repositories/project_repository.dart';
import '../../../data/models/project_status.dart';

class ProjectsProvider extends ChangeNotifier {
  final ProjectRepository _repository;

  List<ProjectModel> _projects = [];
  bool _isLoading = false;
  String? _error;

  ProjectsProvider(this._repository) {
    // Avoid notifying during the widget build phase
    Future.microtask(() => fetchProjects());
  }

  List<ProjectModel> get projects => _projects;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchProjects({bool forceRefresh = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _projects = await _repository.getProjects(forceRefresh: forceRefresh);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProjectStatus(String projectId, ProjectStatus status, int delayDays) async {
    try {
      await _repository.updateProjectStatus(projectId, status, delayDays);
      // Reload projects to sync with updated data
      _projects = await _repository.getProjects(forceRefresh: false);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
