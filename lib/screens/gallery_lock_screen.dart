import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_lock_provider.dart';

class GalleryLockScreen extends StatelessWidget {
  const GalleryLockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gallery Lock'),
      ),
      body: Consumer<AppLockProvider>(
        builder: (context, provider, child) {
          if (provider.hiddenFiles.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.photo_library_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No files hidden yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => _showAddFileDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Hide Files'),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: provider.hiddenFiles.length,
            itemBuilder: (context, index) {
              final filePath = provider.hiddenFiles[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.image, size: 40),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      color: Colors.red,
                      onPressed: () {
                        provider.removeHiddenFile(filePath);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('File unhidden')),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddFileDialog(context),
        child: const Icon(Icons.add),
        tooltip: 'Hide File',
      ),
    );
  }

  void _showAddFileDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hide Files'),
        content: const Text(
          'Select photos or videos to hide. These files will be protected by your password.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _addSampleFile(context);
            },
            child: const Text('Add Sample'),
          ),
        ],
      ),
    );
  }

  void _addSampleFile(BuildContext context) {
    final provider = Provider.of<AppLockProvider>(context, listen: false);
    final sampleFiles = [
      'photo_001.jpg',
      'photo_002.jpg',
      'video_001.mp4',
      'screenshot_001.png',
    ];

    for (final file in sampleFiles) {
      provider.addHiddenFile(file);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sample files added')),
    );
  }
}

