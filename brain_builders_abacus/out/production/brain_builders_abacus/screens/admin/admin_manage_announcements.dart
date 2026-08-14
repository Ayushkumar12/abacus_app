import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/announcement.dart';

class AdminManageAnnouncements extends StatefulWidget {
  const AdminManageAnnouncements({super.key});

  @override
  State<AdminManageAnnouncements> createState() => _AdminManageAnnouncementsState();
}

class _AdminManageAnnouncementsState extends State<AdminManageAnnouncements> {
  final ApiService _apiService = ApiService();
  List<AnnouncementModel> _announcements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAnnouncements();
  }

  Future<void> _fetchAnnouncements() async {
    setState(() => _isLoading = true);
    try {
      final list = await _apiService.getAnnouncements();
      setState(() {
        _announcements = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showAnnouncementDialog({AnnouncementModel? ann}) {
    final titleController = TextEditingController(text: ann?.title ?? '');
    final contentController = TextEditingController(text: ann?.content ?? '');
    final dateController = TextEditingController(text: ann?.dateStr ?? '');

    // Default to current date if empty
    if (dateController.text.isEmpty) {
      final now = DateTime.now();
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      dateController.text = '${now.day} ${months[now.month - 1]} ${now.year}';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ann == null ? 'Add Announcement' : 'Edit Announcement'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: contentController,
                decoration: const InputDecoration(labelText: 'Content'),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: dateController,
                decoration: const InputDecoration(labelText: 'Display Date (e.g. 30 May 2026)'),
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
              if (titleController.text.trim().isEmpty || contentController.text.trim().isEmpty) return;

              Navigator.pop(context);
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator()),
              );

              bool success;
              if (ann == null) {
                success = await _apiService.createAnnouncement(
                  titleController.text.trim(),
                  contentController.text.trim(),
                  dateController.text.trim(),
                );
              } else {
                success = await _apiService.updateAnnouncement(
                  ann.id,
                  titleController.text.trim(),
                  contentController.text.trim(),
                  dateController.text.trim(),
                );
              }

              if (!context.mounted) return;
              Navigator.pop(context); // Pop loader
              _fetchAnnouncements(); // Refresh

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? 'Announcement saved' : 'Failed to save'),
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

  void _deleteAnnouncement(int id) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Announcement?'),
        content: const Text('Are you sure you want to delete this announcement?'),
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

              final success = await _apiService.deleteAnnouncement(id);
              if (!context.mounted) return;
              Navigator.pop(context); // Pop loader
              _fetchAnnouncements(); // Refresh

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? 'Deleted' : 'Failed to delete'),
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
        title: const Text('Manage Announcements', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchAnnouncements,
              child: _announcements.isEmpty
                  ? const Center(child: Text('No announcements added yet.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _announcements.length,
                      itemBuilder: (context, index) {
                        final ann = _announcements[index];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.campaign_outlined, color: Colors.red),
                            ),
                            title: Text(
                              ann.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(ann.dateStr, style: const TextStyle(fontSize: 11, color: Colors.blue)),
                                const SizedBox(height: 4),
                                Text(ann.content, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, color: Colors.green),
                                  onPressed: () => _showAnnouncementDialog(ann: ann),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () => _deleteAnnouncement(ann.id),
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
        onPressed: () => _showAnnouncementDialog(),
      ),
    );
  }
}
