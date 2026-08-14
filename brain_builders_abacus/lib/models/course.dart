class CourseModel {
  final int id;
  final String name;
  final String description;
  final String iconName;
  final String? iconUrl;
  final String? iconData;

  CourseModel({
    required this.id,
    required this.name,
    required this.description,
    required this.iconName,
    this.iconUrl,
    this.iconData,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      iconName: json['icon_name'] ?? 'abacus',
      iconUrl: json['icon_url'],
      iconData: json['icon_data'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon_name': iconName,
      'icon_url': iconUrl,
      'icon_data': iconData,
    };
  }
}
