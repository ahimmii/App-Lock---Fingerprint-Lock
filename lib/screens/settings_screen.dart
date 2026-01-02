import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/app_lock_provider.dart';
import 'pin_setup_screen.dart';
import 'pattern_setup_screen.dart';
import 'theme_settings_screen.dart';
import 'icon_disguise_screen.dart';
import 'lock_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          _buildSectionHeader('Security'),
          _buildLockTypeSetting(context),
          _buildAutoLockSetting(context),
          _buildSectionHeader('Privacy'),
          _buildIntruderSetting(context),
          _buildSectionHeader('Appearance'),
          _buildThemeSetting(context),
          _buildIconDisguiseSetting(context),
          _buildSectionHeader('About'),
          _buildAboutSection(context),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildLockTypeSetting(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return ListTile(
          leading: const Icon(Icons.lock),
          title: const Text('Lock Type'),
          subtitle: Text(authProvider.lockType.toUpperCase()),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            _showLockTypeDialog(context, authProvider);
          },
        );
      },
    );
  }

  Widget _buildAutoLockSetting(BuildContext context) {
    return Consumer<AppLockProvider>(
      builder: (context, provider, child) {
        return ListTile(
          leading: const Icon(Icons.timer),
          title: const Text('Auto Re-Lock'),
          subtitle: Text('${provider.autoLockTime} minutes'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            _showAutoLockDialog(context, provider);
          },
        );
      },
    );
  }

  Widget _buildIntruderSetting(BuildContext context) {
    return Consumer<AppLockProvider>(
      builder: (context, provider, child) {
        return ListTile(
          leading: const Icon(Icons.camera_alt),
          title: const Text('Intruder Camera'),
          subtitle: const Text('Take photo on wrong password'),
          trailing: Switch(
            value: provider.intruderEnabled,
            onChanged: (value) {
              provider.setIntruderEnabled(value);
            },
          ),
        );
      },
    );
  }

  Widget _buildThemeSetting(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.palette),
      title: const Text('Themes'),
      subtitle: const Text('Customize appearance'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ThemeSettingsScreen()),
        );
      },
    );
  }

  Widget _buildIconDisguiseSetting(BuildContext context) {
    return Consumer<AppLockProvider>(
      builder: (context, provider, child) {
        return ListTile(
          leading: const Icon(Icons.masks),
          title: const Text('Icon Disguise'),
          subtitle: Text(
            provider.iconDisguise.isEmpty
                ? 'Disguise App Lock icon'
                : 'Disguised as ${provider.iconDisguise}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const IconDisguiseScreen()),
            );
          },
        );
      },
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.info),
          title: const Text('App Version'),
          subtitle: const Text('1.0.0'),
        ),
        ListTile(
          leading: const Icon(Icons.privacy_tip),
          title: const Text('Privacy Policy'),
          onTap: () {
            // Navigate to privacy policy
          },
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Lock App'),
          onTap: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => LockScreen()),
            );
          },
        ),
      ],
    );
  }

  void _showLockTypeDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Lock Type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.pin),
              title: const Text('PIN'),
              trailing: authProvider.lockType == 'pin'
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () async {
                Navigator.pop(context);
                if (!authProvider.hasPin) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PinSetupScreen(),
                    ),
                  );
                } else {
                  await authProvider.setLockType('pin');
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.gesture),
              title: const Text('Pattern'),
              trailing: authProvider.lockType == 'pattern'
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () async {
                Navigator.pop(context);
                if (!authProvider.hasPattern) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PatternSetupScreen(),
                    ),
                  );
                } else {
                  await authProvider.setLockType('pattern');
                }
              },
            ),
            if (authProvider.isBiometricAvailable)
              ListTile(
                leading: const Icon(Icons.fingerprint),
                title: const Text('Fingerprint'),
                trailing: authProvider.lockType == 'fingerprint'
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () async {
                  Navigator.pop(context);
                  await authProvider.setLockType('fingerprint');
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showAutoLockDialog(BuildContext context, AppLockProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Auto Re-Lock Time'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [1, 5, 10, 15, 30].map((minutes) {
            return ListTile(
              title: Text('$minutes minutes'),
              trailing: provider.autoLockTime == minutes
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () {
                provider.setAutoLockTime(minutes);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

