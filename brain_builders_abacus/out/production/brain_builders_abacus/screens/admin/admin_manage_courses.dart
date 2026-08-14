import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/course.dart';

class AdminManageCourses extends StatefulWidget {
  const AdminManageCourses({super.key});

  @override
  State<AdminManageCourses> createState() => _AdminManageCoursesState();
}

class _AdminManageCoursesState extends State<AdminManageCourses> {
  final ApiService _apiService = ApiService();
  List<CourseModel> _courses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCourses();
  }

  Future<void> _fetchCourses() async {
    setState(() => _isLoading = true);
    try {
      final list = await _apiService.getCourses();
      setState(() {
        _courses = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showCourseDialog({CourseModel? course}) {
    final nameController = TextEditingController(text: course?.name ?? '');
    final descController = TextEditingController(text: course?.description ?? '');
    String iconName = course?.iconName ?? 'abacus';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(course == null ? 'Add Course' : 'Edit Course'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Course Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: iconName,
                decoration: const InputDecoration(labelText: 'Icon Template'),
                items: const [
                  DropdownMenuItem(value: 'abacus', child: Text('Abacus')),
                  DropdownMenuItem(value: 'vedic_maths', child: Text('Vedic Maths')),
                  DropdownMenuItem(value: 'chess', child: Text('Chess')),
                  DropdownMenuItem(value: 'rubiks_cube', child: Text('Rubik\'s Cube')),
                ],
                onChanged: (val) {
                  if (val != null) iconName = val;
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
              if (nameController.text.trim().isEmpty) return;
              
              Navigator.pop(context);
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator()),
              );

              bool success;
              if (course == null) {
                success = await _apiService.createCourse(
                  nameController.text.trim(),
                  descController.text.trim(),
                  iconName,
                );
              } else {
                success = await _apiService.updateCourse(
                  course.id,
                  nameController.text.trim(),
                  descController.text.trim(),
                  iconName,
                );
              }

              if (!context.mounted) return;
              Navigator.pop(context); // Pop loader
              _fetchCourses(); // Refresh list
              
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

  void _deleteCourse(int id) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Course?'),
        content: const Text('This will delete all quizzes and questions associated with this course. Proceed?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Pop warning
              
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator()),
              );

              final success = await _apiService.deleteCourse(id);
              if (!context.mounted) return;
              Navigator.pop(context); // Pop loader
              _fetchCourses(); // Refresh list

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? 'Course deleted' : 'Failed to delete'),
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
        title: const Text('Manage Courses', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchCourses,
              child: _courses.isEmpty
                  ? const Center(child: Text('No courses added yet.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _courses.length,
                      itemBuilder: (context, index) {
                        final course = _courses[index];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.menu_book, color: Color(0xFF007AFF)),
                            ),
                            title: Text(
                              course.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            subtitle: Text(
                              course.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, color: Colors.green),
                                  onPressed: () => _showCourseDialog(course: course),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () => _deleteCourse(course.id),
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
        onPressed: () => _showCourseDialog(),
      ),
    );
  }
}
