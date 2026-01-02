import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_lock_provider.dart';

class LockedAppsScreen extends StatefulWidget {
  const LockedAppsScreen({super.key});

  @override
  State<LockedAppsScreen> createState() => _LockedAppsScreenState();
}

class _LockedAppsScreenState extends State<LockedAppsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Locked Apps'),
      ),
      body: Consumer<AppLockProvider>(
        builder: (context, provider, child) {
          if (provider.lockedApps.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_open,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No apps locked yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _showAddAppDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Apps to Lock'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.lockedApps.length,
            itemBuilder: (context, index) {
              final appName = provider.lockedApps[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor,
                    child: const Icon(Icons.android, color: Colors.white),
                  ),
                  title: Text(appName),
                  subtitle: Row(
                    children: [
                      const Text('Locked'),
                      if (provider.isAppHidden(appName))
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Row(
                            children: [
                              Icon(Icons.visibility_off, size: 14, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text('Hidden', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                            ],
                          ),
                        ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          provider.isAppHidden(appName) ? Icons.visibility_off : Icons.visibility,
                          color: provider.isAppHidden(appName) ? Colors.orange : Colors.grey,
                        ),
                        onPressed: () {
                          if (provider.isAppHidden(appName)) {
                            provider.removeHiddenApp(appName);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('$appName is now visible')),
                            );
                          } else {
                            provider.addHiddenApp(appName);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('$appName is now hidden from home screen')),
                            );
                          }
                        },
                        tooltip: provider.isAppHidden(appName) ? 'Show App' : 'Hide App',
                      ),
                      Switch(
                        value: true,
                        onChanged: (value) {
                          provider.removeLockedApp(appName);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('$appName unlocked')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddAppDialog,
        child: const Icon(Icons.add),
        tooltip: 'Add App',
      ),
    );
  }

  void _showAddAppDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add App to Lock'),
        content: const Text(
          'Select an app from your device to lock. Note: Full app locking requires device administrator permissions.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _addSampleApp();
            },
            child: const Text('Add Sample'),
          ),
        ],
      ),
    );
  }

  void _addSampleApp() {
    final provider = Provider.of<AppLockProvider>(context, listen: false);
    final sampleApps = [
      'WhatsApp',
      'Messenger',
      'Facebook',
      'Instagram',
      'Twitter',
      'Gmail',
      'Photos',
      'Settings',
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select App'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sampleApps.length,
            itemBuilder: (context, index) {
              final app = sampleApps[index];
              final isLocked = provider.lockedApps.contains(app);
              return ListTile(
                title: Text(app),
                trailing: isLocked
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: isLocked
                    ? null
                    : () {
                        provider.addLockedApp(app);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('$app locked')),
                        );
                      },
              );
            },
          ),
        ),
      ),
    );
  }
}

