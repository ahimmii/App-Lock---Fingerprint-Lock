import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_lock_provider.dart';
import '../utils/app_constants.dart';

class IconDisguiseScreen extends StatelessWidget {
  const IconDisguiseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Icon Disguise'),
      ),
      body: Consumer<AppLockProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.masks,
                              color: Theme.of(context).primaryColor,
                              size: 32,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Icon Disguise',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Camouflage App Lock as another app to keep it hidden from prying eyes. When enabled, App Lock will appear as the selected app icon on your home screen.',
                          style: TextStyle(
                            color: Colors.grey[600],
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Choose Disguise Icon',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildDisguiseOption(
                  context,
                  provider,
                  icon: Icons.calculate,
                  title: 'Calculator',
                  disguiseType: AppConstants.disguiseCalculator,
                  description: 'Disguise as Calculator app',
                ),
                const SizedBox(height: 12),
                _buildDisguiseOption(
                  context,
                  provider,
                  icon: Icons.wb_sunny,
                  title: 'Weather',
                  disguiseType: AppConstants.disguiseWeather,
                  description: 'Disguise as Weather app',
                ),
                const SizedBox(height: 12),
                _buildDisguiseOption(
                  context,
                  provider,
                  icon: Icons.note,
                  title: 'Notes',
                  disguiseType: AppConstants.disguiseNotes,
                  description: 'Disguise as Notes app',
                ),
                const SizedBox(height: 24),
                if (provider.iconDisguise.isNotEmpty) ...[
                  Card(
                    color: Colors.orange[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.info, color: Colors.orange[700]),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'To apply the disguise, you may need to restart your device or use a launcher that supports icon replacement.',
                              style: TextStyle(
                                color: Colors.orange[900],
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDisguiseOption(
    BuildContext context,
    AppLockProvider provider, {
    required IconData icon,
    required String title,
    required String disguiseType,
    required String description,
  }) {
    final isSelected = provider.iconDisguise == disguiseType;

    return Card(
      elevation: isSelected ? 4 : 1,
      color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.1) : null,
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Colors.grey[300],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: isSelected ? Colors.white : Colors.grey[700],
            size: 28,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Text(description),
        trailing: isSelected
            ? Icon(
                Icons.check_circle,
                color: Theme.of(context).primaryColor,
              )
            : null,
        onTap: () {
          if (isSelected) {
            // Disable disguise
            provider.setIconDisguise('');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Icon disguise disabled')),
            );
          } else {
            provider.setIconDisguise(disguiseType);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('App Lock will appear as $title')),
            );
          }
        },
      ),
    );
  }
}

