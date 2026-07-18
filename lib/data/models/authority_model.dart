class AuthorityModel {
  final String name;
  final int totalProjects;
  final int completedProjects;
  final double averageProgress; // percentage
  final double successRate; // percentage (completed / total)

  const AuthorityModel({
    required this.name,
    required this.totalProjects,
    required this.completedProjects,
    required this.averageProgress,
    required this.successRate,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'totalProjects': totalProjects,
        'completedProjects': completedProjects,
        'averageProgress': averageProgress,
        'successRate': successRate,
      };

  factory AuthorityModel.fromJson(Map<String, dynamic> json) {
    return AuthorityModel(
      name: json['name'] as String,
      totalProjects: json['totalProjects'] as int,
      completedProjects: json['completedProjects'] as int,
      averageProgress: (json['averageProgress'] as num).toDouble(),
      successRate: (json['successRate'] as num).toDouble(),
    );
  }
}
