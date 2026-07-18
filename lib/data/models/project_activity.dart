class ProjectActivity {
  final String id;
  final String description;
  final DateTime timestamp;
  final String category; // e.g. "Milestone", "Delay", "Material", "Inspection"

  const ProjectActivity({
    required this.id,
    required this.description,
    required this.timestamp,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'description': description,
        'timestamp': timestamp.toIso8601String(),
        'category': category,
      };

  factory ProjectActivity.fromJson(Map<String, dynamic> json) {
    return ProjectActivity(
      id: json['id'] as String,
      description: json['description'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      category: json['category'] as String,
    );
  }
}
