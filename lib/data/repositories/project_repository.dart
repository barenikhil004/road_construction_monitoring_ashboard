import 'dart:convert';
import 'package:dio/dio.dart';
import '../../core/services/storage_service.dart';
import '../datasources/local/dummy_projects_data.dart';
import '../models/project_model.dart';
import '../models/authority_model.dart';
import '../models/notification_model.dart';
import '../models/project_status.dart';

abstract class ProjectRepository {
  Future<List<ProjectModel>> getProjects({bool forceRefresh = false});
  Future<ProjectModel?> getProjectById(String id);
  Future<List<AuthorityModel>> getAuthorityPerformance();
  Future<List<NotificationModel>> getNotifications({bool forceRefresh = false});
  Future<void> markNotificationAsRead(String id);
  Future<void> updateProjectStatus(String projectId, ProjectStatus status, int delayDays);
}

class ProjectRepositoryImpl implements ProjectRepository {
  final StorageService _storageService;
  final Dio _dio;

  ProjectRepositoryImpl(this._storageService, this._dio) {
    // Configured for future remote API endpoint integration
    _dio.options.baseUrl = 'https://api.infrastructure.gov/v1';
  }

  // Simulate network delay
  Future<void> _simulateNetworkDelay() async {
    await Future.delayed(const Duration(milliseconds: 800));
  }

  @override
  Future<List<ProjectModel>> getProjects({bool forceRefresh = false}) async {
    // 1. Check local cache first (unless forceRefresh is requested)
    if (!forceRefresh) {
      final cachedJson = _storageService.getCachedProjects();
      if (cachedJson != null) {
        try {
          final List<dynamic> decoded = jsonDecode(cachedJson);
          return decoded.map((e) => ProjectModel.fromJson(e as Map<String, dynamic>)).toList();
        } catch (_) {
          // Fallback if cache is corrupted
        }
      }
    }

    // 2. Simulate API Call using Dio (we make a mock request or mock response)
    await _simulateNetworkDelay();

    // Cache the dummy data locally
    final jsonStr = jsonEncode(dummyProjectsJson);
    await _storageService.cacheProjects(jsonStr);

    return dummyProjectsJson.map((e) => ProjectModel.fromJson(e)).toList();
  }

  @override
  Future<ProjectModel?> getProjectById(String id) async {
    final projects = await getProjects();
    try {
      return projects.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<AuthorityModel>> getAuthorityPerformance() async {
    final projects = await getProjects();
    
    // Group projects by authority
    final Map<String, List<ProjectModel>> authGroups = {};
    for (var project in projects) {
      authGroups.putIfAbsent(project.authority, () => []).add(project);
    }

    final List<AuthorityModel> authorities = [];
    authGroups.forEach((authName, projectList) {
      final total = projectList.length;
      final completed = projectList.where((p) => p.status == ProjectStatus.completed).length;
      final sumProgress = projectList.map((p) => p.completionPercentage).reduce((a, b) => a + b);
      final averageProgress = sumProgress / total;
      final successRate = (completed / total) * 100;

      authorities.add(AuthorityModel(
        name: authName,
        totalProjects: total,
        completedProjects: completed,
        averageProgress: double.parse(averageProgress.toStringAsFixed(1)),
        successRate: double.parse(successRate.toStringAsFixed(1)),
      ));
    });

    return authorities;
  }

  @override
  Future<List<NotificationModel>> getNotifications({bool forceRefresh = false}) async {
    await _simulateNetworkDelay();
    
    final readIds = _storageService.getReadNotifications();

    return dummyNotificationsJson.map((e) {
      final id = e['id'] as String;
      return NotificationModel(
        id: id,
        title: e['title'] as String,
        message: e['message'] as String,
        timestamp: DateTime.parse(e['timestamp'] as String),
        isRead: readIds.contains(id) ? true : e['isRead'] as bool,
        type: e['type'] as String,
      );
    }).toList();
  }

  @override
  Future<void> markNotificationAsRead(String id) async {
    await _storageService.markNotificationAsRead(id);
  }

  @override
  Future<void> updateProjectStatus(String projectId, ProjectStatus status, int delayDays) async {
    final projects = await getProjects();
    final index = projects.indexWhere((p) => p.id == projectId);
    if (index != -1) {
      var updatedProj = projects[index].copyWith(
        status: status,
        delayDays: delayDays,
        completionPercentage: status == ProjectStatus.completed ? 100.0 : null,
      );
      
      // Update our list and write back to cache
      projects[index] = updatedProj;
      final jsonStr = jsonEncode(projects.map((p) => p.toJson()).toList());
      await _storageService.cacheProjects(jsonStr);
    }
  }
}
