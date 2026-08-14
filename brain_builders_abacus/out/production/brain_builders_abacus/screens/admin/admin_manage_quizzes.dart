import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/quiz.dart';
import '../../models/question.dart';
import '../../models/course.dart';

class AdminManageQuizzes extends StatefulWidget {
  const AdminManageQuizzes({super.key});

  @override
  State<AdminManageQuizzes> createState() => _AdminManageQuizzesState();
}

class _AdminManageQuizzesState extends State<AdminManageQuizzes> {
  final ApiService _apiService = ApiService();
  List<QuizModel> _quizzes = [];
  List<CourseModel> _courses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchQuizzesAndCourses();
  }

  Future<void> _fetchQuizzesAndCourses() async {
    setState(() => _isLoading = true);
    try {
      final listQ = await _apiService.getQuizzes();
      final listC = await _apiService.getCourses();
      setState(() {
        _quizzes = listQ;
        _courses = listC;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showQuizDialog({QuizModel? quiz}) {
    if (_courses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one course first.')),
      );
      return;
    }

    final titleController = TextEditingController(text: quiz?.title ?? '');
    final descController = TextEditingController(text: quiz?.description ?? '');
    int selectedCourseId = quiz?.courseId ?? _courses.first.id;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(quiz == null ? 'Add Quiz' : 'Edit Quiz'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: selectedCourseId,
                decoration: const InputDecoration(labelText: 'Select Course'),
                items: _courses.map((e) {
                  return DropdownMenuItem<int>(value: e.id, child: Text(e.name));
                }).toList(),
                onChanged: (val) {
                  if (val != null) selectedCourseId = val;
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Quiz Title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Quiz Description'),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (titleController.text.trim().isEmpty) return;
              
              Navigator.pop(context);
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator()),
              );

              bool success;
              if (quiz == null) {
                success = await _apiService.createQuiz(
                  selectedCourseId,
                  titleController.text.trim(),
                  descController.text.trim(),
                );
              } else {
                success = await _apiService.updateQuiz(
                  quiz.id,
                  selectedCourseId,
                  titleController.text.trim(),
                  descController.text.trim(),
                );
              }

              if (!context.mounted) return;
              Navigator.pop(context); // Pop loader
              _fetchQuizzesAndCourses(); // Refresh
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? 'Saved successfully' : 'Failed to save'),
                  backgroundColor: success ? Colors.green : Colors.red,
                ),
              );
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
  }

  void _deleteQuiz(int id) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Quiz?'),
        content: const Text('This will delete all questions and history for this quiz. Proceed?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator()),
              );

              final success = await _apiService.deleteQuiz(id);
              if (!context.mounted) return;
              Navigator.pop(context); // Pop loader
              _fetchQuizzesAndCourses(); // Refresh

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? 'Quiz deleted' : 'Failed to delete'),
                  backgroundColor: success ? Colors.green : Colors.red,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF007AFF),
        title: const Text('Manage Quizzes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchQuizzesAndCourses,
              child: _quizzes.isEmpty
                  ? const Center(child: Text('No quizzes added yet.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _quizzes.length,
                      itemBuilder: (context, index) {
                        final quiz = _quizzes[index];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.help_outline, color: Colors.orange),
                            ),
                            title: Text(
                              quiz.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${quiz.courseName} • ${quiz.numQuestions} Questions', style: const TextStyle(fontSize: 12)),
                                const SizedBox(height: 4),
                                Text(quiz.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Manage Questions icon
                                IconButton(
                                  icon: const Icon(Icons.list_alt_outlined, color: Colors.blue),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => AdminManageQuestionsScreen(quiz: quiz),
                                      ),
                                    ).then((value) => _fetchQuizzesAndCourses());
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, color: Colors.green),
                                  onPressed: () => _showQuizDialog(quiz: quiz),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () => _deleteQuiz(quiz.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF007AFF),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _showQuizDialog(),
      ),
    );
  }
}

// ==========================================
// SUB-SCREEN: QUESTIONS MANAGEMENT
// ==========================================

class AdminManageQuestionsScreen extends StatefulWidget {
  final QuizModel quiz;

  const AdminManageQuestionsScreen({super.key, required this.quiz});

  @override
  State<AdminManageQuestionsScreen> createState() => _AdminManageQuestionsScreenState();
}

class _AdminManageQuestionsScreenState extends State<AdminManageQuestionsScreen> {
  final ApiService _apiService = ApiService();
  List<QuestionModel> _questions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchQuestions();
  }

  Future<void> _fetchQuestions() async {
    setState(() => _isLoading = true);
    try {
      final list = await _apiService.getQuizQuestions(widget.quiz.id);
      setState(() {
        _questions = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showQuestionDialog({QuestionModel? q}) {
    final textController = TextEditingController(text: q?.questionText ?? '');
    final optAController = TextEditingController(text: q?.optionA ?? '');
    final optBController = TextEditingController(text: q?.optionB ?? '');
    final optCController = TextEditingController(text: q?.optionC ?? '');
    final optDController = TextEditingController(text: q?.optionD ?? '');
    String correctOpt = q?.correctOption ?? 'A';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(q == null ? 'Add Question' : 'Edit Question'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: textController,
                decoration: const InputDecoration(labelText: 'Question Text'),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: optAController,
                decoration: const InputDecoration(labelText: 'Option A'),
              ),
              TextField(
                controller: optBController,
                decoration: const InputDecoration(labelText: 'Option B'),
              ),
              TextField(
                controller: optCController,
                decoration: const InputDecoration(labelText: 'Option C'),
              ),
              TextField(
                controller: optDController,
                decoration: const InputDecoration(labelText: 'Option D'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: correctOpt,
                decoration: const InputDecoration(labelText: 'Correct Option'),
                items: const [
                  DropdownMenuItem(value: 'A', child: Text('Option A')),
                  DropdownMenuItem(value: 'B', child: Text('Option B')),
                  DropdownMenuItem(value: 'C', child: Text('Option C')),
                  DropdownMenuItem(value: 'D', child: Text('Option D')),
                ],
                onChanged: (val) {
                  if (val != null) correctOpt = val;
                },
              )
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (textController.text.trim().isEmpty ||
                  optAController.text.trim().isEmpty ||
                  optBController.text.trim().isEmpty) {
                return;
              }

              Navigator.pop(context);
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator()),
              );

              bool success;
              if (q == null) {
                success = await _apiService.addQuestion(
                  quizId: widget.quiz.id,
                  questionText: textController.text.trim(),
                  optionA: optAController.text.trim(),
                  optionB: optBController.text.trim(),
                  optionC: optCController.text.trim(),
                  optionD: optDController.text.trim(),
                  correctOption: correctOpt,
                );
              } else {
                success = await _apiService.updateQuestion(
                  id: q.id,
                  questionText: textController.text.trim(),
                  optionA: optAController.text.trim(),
                  optionB: optBController.text.trim(),
                  optionC: optCController.text.trim(),
                  optionD: optDController.text.trim(),
                  correctOption: correctOpt,
                );
              }

              if (!context.mounted) return;
              Navigator.pop(context); // Pop loader
              _fetchQuestions(); // Refresh

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? 'Question saved' : 'Failed to save'),
                  backgroundColor: success ? Colors.green : Colors.red,
                ),
              );
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
  }

  void _deleteQuestion(int id) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Question?'),
        content: const Text('Are you sure you want to delete this question?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator()),
              );

              final success = await _apiService.deleteQuestion(id);
              if (!context.mounted) return;
              Navigator.pop(context); // Pop loader
              _fetchQuestions(); // Refresh

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? 'Question deleted' : 'Failed to delete'),
                  backgroundColor: success ? Colors.green : Colors.red,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF007AFF),
        title: Text(widget.quiz.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _questions.length,
              itemBuilder: (context, index) {
                final q = _questions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Question ${index + 1}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF007AFF), fontSize: 13),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, color: Colors.green, size: 20),
                                  onPressed: () => _showQuestionDialog(q: q),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                  onPressed: () => _deleteQuestion(q.id),
                                ),
                              ],
                            )
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          q.questionText,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B)),
                        ),
                        const SizedBox(height: 12),
                        _buildOptionSummary('A', q.optionA, q.correctOption == 'A'),
                        _buildOptionSummary('B', q.optionB, q.correctOption == 'B'),
                        _buildOptionSummary('C', q.optionC, q.correctOption == 'C'),
                        _buildOptionSummary('D', q.optionD, q.correctOption == 'D'),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF007AFF),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _showQuestionDialog(),
      ),
    );
  }

  Widget _buildOptionSummary(String char, String text, bool isCorrect) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: isCorrect ? Colors.green : Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              char,
              style: TextStyle(
                color: isCorrect ? Colors.white : Colors.grey.shade600,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isCorrect ? FontWeight.bold : FontWeight.normal,
                color: isCorrect ? Colors.green.shade800 : const Color(0xFF1E293B),
              ),
            ),
          )
        ],
      ),
    );
  }
}
