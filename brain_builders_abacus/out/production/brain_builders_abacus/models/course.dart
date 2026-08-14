class CourseModel {
  final int id;
  final String name;
  final String description;
  final String iconName;

  CourseModel({
    required this.id,
    required this.name,
    required this.description,
    required this.iconName,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      iconName: json['icon_name'] ?? 'abacus',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon_name': iconName,
    };
  }
}
