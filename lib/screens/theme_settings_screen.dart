import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../utils/app_constants.dart';

class ThemeSettingsScreen extends StatelessWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Themes'),
      ),
      body: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildThemeOption(
                context,
                themeProvider,
                title: 'Light Theme',
                themeType: AppConstants.themeLight,
                icon: Icons.light_mode,
                isSelected: themeProvider.themeType == AppConstants.themeLight,
              ),
              const SizedBox(height: 12),
              _buildThemeOption(
                context,
                themeProvider,
                title: 'Dark Theme',
                themeType: AppConstants.themeDark,
                icon: Icons.dark_mode,
                isSelected: themeProvider.themeType == AppConstants.themeDark,
              ),
              const SizedBox(height: 12),
              _buildThemeOption(
                context,
                themeProvider,
                title: 'Custom Theme',
                themeType: AppConstants.themeCustom,
                icon: Icons.palette,
                isSelected: themeProvider.themeType == AppConstants.themeCustom,
              ),
              const SizedBox(height: 24),
              const Text(
                'Custom Colors',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildColorGrid(context, themeProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    ThemeProvider themeProvider, {
    required String title,
    required String themeType,
    required IconData icon,
    required bool isSelected,
  }) {
    return Card(
      elevation: isSelected ? 4 : 1,
      color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.1) : null,
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        trailing: isSelected
            ? Icon(
                Icons.check_circle,
                color: Theme.of(context).primaryColor,
              )
            : null,
        onTap: () {
          themeProvider.setTheme(themeType);
        },
      ),
    );
  }

  Widget _buildColorGrid(BuildContext context, ThemeProvider themeProvider) {
    final colors = [
      Colors.blue,
      Colors.purple,
      Colors.green,
      Colors.orange,
      Colors.red,
      Colors.pink,
      Colors.teal,
      Colors.indigo,
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: colors.length,
      itemBuilder: (context, index) {
        final color = colors[index];
        final isSelected = themeProvider.themeType == AppConstants.themeCustom &&
            Theme.of(context).primaryColor == color;

        return GestureDetector(
          onTap: () {
            themeProvider.setCustomTheme(color);
          },
          child: Container(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.black : Colors.transparent,
                width: 3,
              ),
            ),
            child: isSelected
                ? const Icon(Icons.check, color: Colors.white)
                : null,
          ),
        );
      },
    );
  }
}

