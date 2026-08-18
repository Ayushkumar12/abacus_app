class QuizModel {
  final int id;
  final int courseId;
  final String courseName;
  final String title;
  final String description;
  final int numQuestions;
  final int timeLimit; // Time limit in seconds
  final String type; // 'practice' or 'exam'
  final String targetLevel; // e.g. 'Abacus Level 2', 'All Levels'
  final bool isActive; // true = active, false = non-active (greyscale)
  final bool isResultsPublished; // Only for exams: true = published by admin, false = pending publish

  QuizModel({
    required this.id,
    required this.courseId,
    required this.courseName,
    required this.title,
    required this.description,
    required this.numQuestions,
    required this.timeLimit,
    this.type = 'practice',
    this.targetLevel = 'Level 1',
    this.isActive = true,
    this.isResultsPublished = false,
  });

  static int? getCanonicalLevel(String? levelStr) {
    if (levelStr == null || levelStr.trim().isEmpty) return null;
    final match = RegExp(r'level\s*([1-8])', caseSensitive: false).firstMatch(levelStr) ??
                  RegExp(r'\b([1-8])\b').firstMatch(levelStr);
    if (match != null) {
      return int.tryParse(match.group(1)!);
    }
    return null;
  }

  static bool isStrictLevelMatch(String? studentLevel, String? targetLevel) {
    final s = getCanonicalLevel(studentLevel);
    final t = getCanonicalLevel(targetLevel);
    if (s != null && t != null) return s == t;
    if (studentLevel == null || targetLevel == null) return false;
    return studentLevel.trim().toLowerCase() == targetLevel.trim().toLowerCase();
  }

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    final activeVal = json['is_active'];
    bool activeBool = true;
    if (activeVal != null) {
      if (activeVal is bool) {
        activeBool = activeVal;
      } else if (activeVal is num) {
        activeBool = activeVal == 1;
      }
    }

    final pubVal = json['is_results_published'];
    bool pubBool = false;
    if (pubVal != null) {
      if (pubVal is bool) {
        pubBool = pubVal;
      } else if (pubVal is num) {
        pubBool = pubVal == 1;
      }
    }

    final rawNum = json['num_questions'];
    int numQuestions = 0;
    if (rawNum != null) {
      if (rawNum is int) {
        numQuestions = rawNum;
      } else if (rawNum is num) {
        numQuestions = rawNum.toInt();
      } else {
        numQuestions = int.tryParse(rawNum.toString()) ?? 0;
      }
    }

    return QuizModel(
      id: json['id'],
      courseId: json['course_id'],
      courseName: json['course_name'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      numQuestions: numQuestions,
      timeLimit: json['time_limit'] ?? 120, // default 120s (2 minutes)
      type: json['type'] ?? 'practice',
      targetLevel: json['target_level'] ?? 'Level 1',
      isActive: activeBool,
      isResultsPublished: pubBool,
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
      'time_limit': timeLimit,
      'type': type,
      'target_level': targetLevel,
      'is_active': isActive ? 1 : 0,
      'is_results_published': isResultsPublished ? 1 : 0,
    };
  }
}
