import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'pin_setup_screen.dart';
import 'pattern_setup_screen.dart';
import 'lock_screen.dart';

class LockTypeSelectionScreen extends StatelessWidget {
  final String lockType;
  
  const LockTypeSelectionScreen({super.key, required this.lockType});

  @override
  Widget build(BuildContext context) {
    if (lockType == 'pin') {
      return const PinSetupScreen(isFirstTime: true);
    } else if (lockType == 'pattern') {
      return const PatternSetupScreen(isFirstTime: true);
    }
    return const Scaffold(body: Center(child: Text('Invalid lock type')));
  }
}

