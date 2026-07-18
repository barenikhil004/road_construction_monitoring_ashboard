class ConstructionStage {
  final String name;
  final double progress; // 0.0 to 100.0
  final bool isCompleted;

  const ConstructionStage({
    required this.name,
    required this.progress,
    required this.isCompleted,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'progress': progress,
        'isCompleted': isCompleted,
      };

  factory ConstructionStage.fromJson(Map<String, dynamic> json) {
    return ConstructionStage(
      name: json['name'] as String,
      progress: (json['progress'] as num).toDouble(),
      isCompleted: json['isCompleted'] as bool,
    );
  }
}
