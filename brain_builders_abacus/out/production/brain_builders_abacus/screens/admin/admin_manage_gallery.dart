import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../models/gallery_item.dart';

class AdminManageGallery extends StatefulWidget {
  const AdminManageGallery({super.key});

  @override
  State<AdminManageGallery> createState() => _AdminManageGalleryState();
}

class _AdminManageGalleryState extends State<AdminManageGallery> {
  final ApiService _apiService = ApiService();
  List<GalleryItemModel> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchGallery();
  }

  Future<void> _fetchGallery() async {
    setState(() => _isLoading = true);
    try {
      final list = await _apiService.getGallery();
      setState(() {
        _items = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showAddDialog() {
    final urlController = TextEditingController();
    final captionController = TextEditingController();
    XFile? pickedFile;
    String? pickedFileName;
    List<int>? fileBytes;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add Gallery Photo'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (pickedFile == null) ...[
                    TextField(
                      controller: urlController,
                      decoration: const InputDecoration(
                        labelText: 'Image Web URL',
                        hintText: 'https://images.unsplash.com/...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('OR', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 12),
                  ],
                  if (pickedFile != null) ...[
                    Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: fileBytes != null
                            ? Image.memory(
                                Uint8List.fromList(fileBytes!),
                                fit: BoxFit.cover,
                              )
                            : const Icon(Icons.image, size: 50, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            pickedFileName ?? 'Selected Image',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              pickedFile = null;
                              pickedFileName = null;
                              fileBytes = null;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ] else ...[
                    ElevatedButton.icon(
                      onPressed: () async {
                        final picker = ImagePicker();
                        final file = await picker.pickImage(source: ImageSource.gallery);
                        if (file != null) {
                          final bytes = await file.readAsBytes();
                          setState(() {
                            pickedFile = file;
                            pickedFileName = file.name;
                            fileBytes = bytes;
                          });
                        }
                      },
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Choose Device Image'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF007AFF),
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: captionController,
                    decoration: const InputDecoration(labelText: 'Photo Caption'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  if (captionController.text.trim().isEmpty) return;
                  if (pickedFile == null && urlController.text.trim().isEmpty) return;

                  Navigator.pop(dialogContext); // Pop dialog
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(child: CircularProgressIndicator()),
                  );

                  bool success;
                  if (pickedFile != null && fileBytes != null) {
                    final base64Image = base64Encode(fileBytes!);
                    final mimeType = pickedFile!.path.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';
                    success = await _apiService.createGalleryItem(
                      '',
                      captionController.text.trim(),
                      imageBase64: base64Image,
                      mimeType: mimeType,
                    );
                  } else {
                    success = await _apiService.createGalleryItem(
                      urlController.text.trim(),
                      captionController.text.trim(),
                    );
                  }

                  if (!context.mounted) return;
                  Navigator.pop(context); // Pop loader
                  _fetchGallery(); // Refresh

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? 'Photo added to gallery' : 'Failed to add'),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                },
                child: const Text('Add'),
              )
            ],
          );
        },
      ),
    );
  }

  void _deleteItem(int id) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Photo?'),
        content: const Text('Are you sure you want to remove this photo from the gallery?'),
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

              final success = await _apiService.deleteGalleryItem(id);
              if (!context.mounted) return;
              Navigator.pop(context); // Pop loader
              _fetchGallery(); // Refresh

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? 'Photo removed' : 'Failed to remove'),
                  backgroundColor: success ? Colors.green : Colors.red,
                ),
              );
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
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
        title: const Text('Manage Gallery', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchGallery,
              child: _items.isEmpty
                  ? const Center(child: Text('No photos in gallery.'))
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final photo = _items[index];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          clipBehavior: Clip.antiAlias,
                          elevation: 0,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.network(
                                      photo.imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => Container(
                                        color: Colors.grey.shade200,
                                        child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      right: 6,
                                      child: CircleAvatar(
                                        radius: 18,
                                        backgroundColor: Colors.white.withValues(alpha: 0.9),
                                        child: IconButton(
                                          icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                          padding: EdgeInsets.zero,
                                          onPressed: () => _deleteItem(photo.id),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Text(
                                  photo.caption,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                                ),
                              )
                            ],
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF007AFF),
        onPressed: _showAddDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
