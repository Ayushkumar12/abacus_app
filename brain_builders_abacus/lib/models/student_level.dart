class StudentLevelModel {
  final int id;
  final String name;
  final String description;

  StudentLevelModel({
    required this.id,
    required this.name,
    required this.description,
  });

  factory StudentLevelModel.fromJson(Map<String, dynamic> json) {
    return StudentLevelModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }
}
