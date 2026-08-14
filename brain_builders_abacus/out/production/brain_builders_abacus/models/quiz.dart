class QuizModel {
  final int id;
  final int courseId;
  final String courseName;
  final String title;
  final String description;
  final int numQuestions;

  QuizModel({
    required this.id,
    required this.courseId,
    required this.courseName,
    required this.title,
    required this.description,
    required this.numQuestions,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      id: json['id'],
      courseId: json['course_id'],
      courseName: json['course_name'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      numQuestions: json['num_questions'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_id': courseId,
      'course_name': courseName,
      'title': title,
      'description': description,
      'num_questions': numQuestions,
    };
  }
}
