import 'project_status.dart';
import 'construction_stage.dart';
import 'project_material.dart';
import 'project_activity.dart';

class ProjectModel {
  final String id;
  final String name;
  final String district;
  final String authority;
  final String contractor;
  final double budget; // in USD or local currency (e.g. Millions)
  final double roadLength; // in km
  final DateTime startDate;
  final DateTime endDate;
  final double completionPercentage;
  final ProjectStatus status;
  final int delayDays;
  final List<ConstructionStage> stages;
  final List<ProjectMaterial> materials;
  final List<ProjectActivity> recentActivities;

  const ProjectModel({
    required this.id,
    required this.name,
    required this.district,
    required this.authority,
    required this.contractor,
    required this.budget,
    required this.roadLength,
    required this.startDate,
    required this.endDate,
    required this.completionPercentage,
    required this.status,
    required this.delayDays,
    required this.stages,
    required this.materials,
    required this.recentActivities,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'district': district,
        'authority': authority,
        'contractor': contractor,
        'budget': budget,
        'roadLength': roadLength,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'completionPercentage': completionPercentage,
        'status': status.name,
        'delayDays': delayDays,
        'stages': stages.map((s) => s.toJson()).toList(),
        'materials': materials.map((m) => m.toJson()).toList(),
        'recentActivities': recentActivities.map((a) => a.toJson()).toList(),
      };

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'] as String,
      name: json['name'] as String,
      district: json['district'] as String,
      authority: json['authority'] as String,
      contractor: json['contractor'] as String,
      budget: (json['budget'] as num).toDouble(),
      roadLength: (json['roadLength'] as num).toDouble(),
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      completionPercentage: (json['completionPercentage'] as num).toDouble(),
      status: ProjectStatus.values.byName(json['status'] as String),
      delayDays: json['delayDays'] as int,
      stages: (json['stages'] as List<dynamic>)
          .map((s) => ConstructionStage.fromJson(s as Map<String, dynamic>))
          .toList(),
      materials: (json['materials'] as List<dynamic>)
          .map((m) => ProjectMaterial.fromJson(m as Map<String, dynamic>))
          .toList(),
      recentActivities: (json['recentActivities'] as List<dynamic>)
          .map((a) => ProjectActivity.fromJson(a as Map<String, dynamic>))
          .toList(),
    );
  }

  ProjectModel copyWith({
    String? id,
    String? name,
    String? district,
    String? authority,
    String? contractor,
    double? budget,
    double? roadLength,
    DateTime? startDate,
    DateTime? endDate,
    double? completionPercentage,
    ProjectStatus? status,
    int? delayDays,
    List<ConstructionStage>? stages,
    List<ProjectMaterial>? materials,
    List<ProjectActivity>? recentActivities,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      district: district ?? this.district,
      authority: authority ?? this.authority,
      contractor: contractor ?? this.contractor,
      budget: budget ?? this.budget,
      roadLength: roadLength ?? this.roadLength,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      completionPercentage: completionPercentage ?? this.completionPercentage,
      status: status ?? this.status,
      delayDays: delayDays ?? this.delayDays,
      stages: stages ?? this.stages,
      materials: materials ?? this.materials,
      recentActivities: recentActivities ?? this.recentActivities,
    );
  }
}
