class ProjectMaterial {
  final String name;
  final String quantity; // e.g. "500 Tons", "12,000 bags"
  final String usage;    // e.g. "Foundation and Culverts"

  const ProjectMaterial({
    required this.name,
    required this.quantity,
    required this.usage,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'quantity': quantity,
        'usage': usage,
      };

  factory ProjectMaterial.fromJson(Map<String, dynamic> json) {
    return ProjectMaterial(
      name: json['name'] as String,
      quantity: json['quantity'] as String,
      usage: json['usage'] as String,
    );
  }
}
