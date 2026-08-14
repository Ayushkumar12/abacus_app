import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../models/announcement.dart';
import '../../providers/realtime_sync_provider.dart';

class AdminManageAnnouncements extends StatefulWidget {
  const AdminManageAnnouncements({super.key});

  @override
  State<AdminManageAnnouncements> createState() => _AdminManageAnnouncementsState();
}

class _AdminManageAnnouncementsState extends State<AdminManageAnnouncements> {
  final ApiService _apiService = ApiService();
  List<AnnouncementModel> _announcements = [];
  bool _isLoading = true;
  int _localAnnouncementsVersion = 0;
  RealtimeSyncProvider? _syncProvider;

  @override
  void initState() {
    super.initState();
    _fetchAnnouncements();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncProvider = Provider.of<RealtimeSyncProvider>(context, listen: false);
      _localAnnouncementsVersion = _syncProvider!.announcementsVersion;
      _syncProvider!.addListener(_handleSyncUpdate);
    });
  }

  @override
  void dispose() {
    _syncProvider?.removeListener(_handleSyncUpdate);
    super.dispose();
  }

  void _handleSyncUpdate() {
    if (_syncProvider != null && _syncProvider!.announcementsVersion > _localAnnouncementsVersion) {
      _localAnnouncementsVersion = _syncProvider!.announcementsVersion;
      _fetchAnnouncements();
    }
  }

  Future<void> _fetchAnnouncements() async {
    setState(() => _isLoading = true);
    try {
      final list = await _apiService.getAnnouncements();
      if (mounted) {
        setState(() {
          _announcements = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showAnnouncementDialog({AnnouncementModel? ann}) {
    final titleController = TextEditingController(text: ann?.title ?? '');
    final contentController = TextEditingController(text: ann?.content ?? '');
    final dateController = TextEditingController(text: ann?.dateStr ?? '');
    final versionController = TextEditingController(text: ann?.versionName ?? '');
    final apkUrlController = TextEditingController(text: ann?.apkUrl ?? '');
    
    bool isAppUpdate = ann?.isAppUpdate ?? false;
    bool isUploadingApk = false;

    // Default to current date if empty
    if (dateController.text.isEmpty) {
      final now = DateTime.now();
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      dateController.text = '${now.day} ${months[now.month - 1]} ${now.year}';
    }

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(ann == null ? 'Add Announcement' : 'Edit Announcement'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'e.g. New Version v1.2.0 Released!',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: contentController,
                    decoration: const InputDecoration(
                      labelText: 'Content / Release Notes',
                      hintText: 'Describe whats new in this update...',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: dateController,
                    decoration: const InputDecoration(labelText: 'Display Date (e.g. 30 May 2026)'),
                  ),
                  const SizedBox(height: 16),
                  
                  // App Update Toggle
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.system_update_rounded, color: Color(0xFF007AFF), size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Include App Update APK',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
                        Switch(
                          value: isAppUpdate,
                          activeThumbColor: const Color(0xFF007AFF),
                          onChanged: (val) {
                            setDialogState(() {
                              isAppUpdate = val;
                              if (val && titleController.text.isEmpty) {
                                titleController.text = '🚀 New App Update Available!';
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                  // APK Details section if enabled
                  if (isAppUpdate) ...[
                    const SizedBox(height: 14),
                    TextField(
                      controller: versionController,
                      decoration: const InputDecoration(
                        labelText: 'Version Name',
                        hintText: 'e.g. v1.2.0',
                        prefixIcon: Icon(Icons.sell_outlined, size: 18),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: apkUrlController,
                      decoration: const InputDecoration(
                        labelText: 'APK Download URL / Path',
                        hintText: 'http://... or upload APK file below',
                        prefixIcon: Icon(Icons.link_rounded, size: 18),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: OutlinedButton.icon(
                        icon: isUploadingApk
                            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.upload_file_rounded, size: 18),
                        label: Text(isUploadingApk ? 'Uploading APK...' : 'Upload APK File'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF007AFF),
                          side: const BorderSide(color: Color(0xFF007AFF)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: isUploadingApk
                            ? null
                            : () async {
                                final syncProvider = Provider.of<RealtimeSyncProvider>(context, listen: false);
                                final picker = ImagePicker();
                                final file = await picker.pickMedia();
                                if (file != null) {
                                  if (dialogContext.mounted) {
                                    setDialogState(() => isUploadingApk = true);
                                  }
                                  final lengthMb = (await file.length()) / (1024 * 1024);
                                  syncProvider.startUpload('Uploading ${lengthMb.toStringAsFixed(1)} MB file...');

                                  final bytes = await file.readAsBytes();
                                  final uploadedUrl = await _apiService.uploadApkFile(
                                    bytes,
                                    file.name,
                                    onProgress: (p) => syncProvider.updateUploadProgress(p),
                                  );

                                  syncProvider.endUpload();

                                  if (dialogContext.mounted) {
                                    setDialogState(() {
                                      isUploadingApk = false;
                                      if (uploadedUrl != null) {
                                        apkUrlController.text = uploadedUrl;
                                      }
                                    });
                                  }

                                  if (uploadedUrl == null && mounted) {
                                    ScaffoldMessenger.of(this.context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Failed to upload APK file to server. Please try again.'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007AFF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () async {
                  if (titleController.text.trim().isEmpty || contentController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(content: Text('Please fill in both title and content.')),
                    );
                    return;
                  }
                  if (isAppUpdate && apkUrlController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(content: Text('Please upload an APK file or specify a download URL.')),
                    );
                    return;
                  }

                  final apkUrlVal = isAppUpdate ? apkUrlController.text.trim() : null;
                  final versionVal = isAppUpdate ? versionController.text.trim() : null;

                  Navigator.pop(dialogContext);
                  setState(() => _isLoading = true);
                  final syncProvider = Provider.of<RealtimeSyncProvider>(context, listen: false);
                  syncProvider.startUpload("Saving announcement & pushing update...");
                  syncProvider.updateUploadProgress(0.3);

                  bool success;
                  try {
                    if (ann == null) {
                      success = await _apiService.createAnnouncement(
                        titleController.text.trim(),
                        contentController.text.trim(),
                        dateController.text.trim(),
                        apkUrl: apkUrlVal,
                        versionName: versionVal,
                      );
                    } else {
                      success = await _apiService.updateAnnouncement(
                        ann.id,
                        titleController.text.trim(),
                        contentController.text.trim(),
                        dateController.text.trim(),
                        apkUrl: apkUrlVal,
                        versionName: versionVal,
                      );
                    }
                    syncProvider.updateUploadProgress(0.8);
                  } catch (_) {
                    success = false;
                  }

                  syncProvider.endUpload();

                  if (!mounted) return;
                  _fetchAnnouncements();

                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(
                      content: Text(success ? 'Announcement & Push Notification Sent!' : 'Failed to save'),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                },
                child: const Text('Save & Notify'),
              )
            ],
          );
        },
      ),
    );
  }

  void _deleteAnnouncement(int id) async {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Announcement?'),
        content: const Text('Are you sure you want to delete this announcement?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              setState(() => _isLoading = true);
              
              final syncProvider = Provider.of<RealtimeSyncProvider>(context, listen: false);
              syncProvider.startUpload("Deleting announcement...");
              syncProvider.updateUploadProgress(0.4);

              final success = await _apiService.deleteAnnouncement(id);
              syncProvider.updateUploadProgress(0.9);
              syncProvider.endUpload();

              if (!mounted) return;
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
    final syncProvider = Provider.of<RealtimeSyncProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF007AFF),
        title: const Text('Manage Announcements', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Stack(
        children: [
          RefreshIndicator(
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
                              color: ann.isAppUpdate ? Colors.blue.shade50 : Colors.red.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              ann.isAppUpdate ? Icons.system_update_rounded : Icons.campaign_outlined,
                              color: ann.isAppUpdate ? const Color(0xFF007AFF) : Colors.red,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  ann.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                              ),
                              if (ann.isAppUpdate)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF007AFF),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    ann.versionName != null && ann.versionName!.isNotEmpty
                                        ? ann.versionName!
                                        : 'APK Update',
                                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ann.dateStr, style: const TextStyle(fontSize: 11, color: Colors.blue)),
                              const SizedBox(height: 4),
                              Text(ann.content, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                              if (ann.isAppUpdate && ann.apkUrl != null && ann.apkUrl!.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                InkWell(
                                  onTap: () => ApiService.downloadAndInstallApkInApp(context, ann.apkUrl),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(Icons.download_rounded, size: 14, color: Color(0xFF007AFF)),
                                      SizedBox(width: 4),
                                      Text(
                                        'Download APK',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF007AFF),
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
          
          if (_isLoading)
            Positioned(
              bottom: 24,
              right: 24,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

          // Floating progress indicator in bottom right corner
          Positioned(
            bottom: 20,
            right: 20,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: (syncProvider.uploadProgress != null || syncProvider.downloadProgress != null)
                  ? Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                value: syncProvider.uploadProgress ?? syncProvider.downloadProgress,
                                strokeWidth: 3,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  syncProvider.statusText ?? 'Processing...',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${(((syncProvider.uploadProgress ?? syncProvider.downloadProgress ?? 0) * 100).toInt())}% completed',
                                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF007AFF),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _showAnnouncementDialog(),
      ),
    );
  }
}
