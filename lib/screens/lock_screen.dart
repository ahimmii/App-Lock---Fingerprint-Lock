import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/app_lock_provider.dart';
import 'home_screen.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  int _failedAttempts = 0;
  String _pin = '';
  List<int> _pattern = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAutoLock();
      _tryBiometricAuth();
    });
  }

  void _checkAutoLock() {
    if (!mounted) return;
    final appLockProvider = Provider.of<AppLockProvider>(context, listen: false);
    if (!appLockProvider.shouldAutoLock) {
      _unlock();
    }
  }

  Future<void> _tryBiometricAuth() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.lockType == 'fingerprint') {
      final authenticated = await authProvider.authenticateWithBiometric();
      if (authenticated && mounted) {
        _unlock();
      }
    }
  }

  void _unlock() {
    if (!mounted) return;
    final appLockProvider = Provider.of<AppLockProvider>(context, listen: false);
    appLockProvider.updateUnlockTime();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  Future<void> _handlePinAuth(String enteredPin) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final authenticated = await authProvider.authenticateWithPin(enteredPin);
    
    if (authenticated) {
      _unlock();
    } else {
      _handleFailedAttempt();
    }
  }

  Future<void> _handlePatternAuth(List<int> enteredPattern) async {
    if (!mounted) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final authenticated = await authProvider.authenticateWithPattern(enteredPattern);
    
    if (!mounted) return;
    if (authenticated) {
      _unlock();
    } else {
      _handleFailedAttempt();
    }
  }

  void _handleFailedAttempt() {
    setState(() {
      _failedAttempts++;
      _pin = '';
      _pattern = [];
    });

    final appLockProvider = Provider.of<AppLockProvider>(context, listen: false);
    if (appLockProvider.intruderEnabled) {
      // Trigger intruder camera
      _takeIntruderPhoto();
    }

    if (_failedAttempts >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Too many failed attempts. Please try again later.'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  void _takeIntruderPhoto() {
    // This would trigger the camera to take a photo
    // Implementation would require camera plugin
  }

  void _onNumberPressed(String number) {
    if (_pin.length < 6) {
      setState(() {
        _pin += number;
      });
      if (_pin.length >= 4) {
        _handlePinAuth(_pin);
      }
    }
  }

  void _onDeletePressed() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
      });
    }
  }

  void _onPatternDotTapped(int index) {
    if (!_pattern.contains(index)) {
      setState(() {
        _pattern.add(index);
      });
      if (_pattern.length >= 4) {
        _handlePatternAuth(_pattern);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).colorScheme.secondary,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  const Spacer(),
                  Icon(
                    Icons.lock,
                    size: 80,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'App Lock',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Enter ${authProvider.lockType.toUpperCase()} to unlock',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 50),
                  if (authProvider.lockType == 'pin') _buildPinLock(),
                  if (authProvider.lockType == 'pattern') _buildPatternLock(),
                  if (authProvider.lockType == 'fingerprint')
                    _buildFingerprintLock(),
                  const Spacer(),
                  if (authProvider.lockType == 'pin') _buildNumpad(),
                  if (authProvider.lockType == 'pattern') _buildPatternGrid(),
                  const SizedBox(height: 30),
                  if (authProvider.isBiometricAvailable &&
                      authProvider.lockType != 'fingerprint')
                    TextButton.icon(
                      onPressed: _tryBiometricAuth,
                      icon: const Icon(Icons.fingerprint, color: Colors.white),
                      label: const Text(
                        'Use Fingerprint',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPinLock() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        6,
        (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index < _pin.length
                ? Colors.white
                : Colors.white.withOpacity(0.3),
          ),
        ),
      ),
    );
  }

  Widget _buildPatternLock() {
    return const SizedBox(height: 100);
  }

  Widget _buildFingerprintLock() {
    return IconButton(
      icon: const Icon(Icons.fingerprint, size: 80, color: Colors.white),
      onPressed: _tryBiometricAuth,
    );
  }

  Widget _buildNumpad() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['1', '2', '3']
                .map((num) => _buildNumberButton(num))
                .toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['4', '5', '6']
                .map((num) => _buildNumberButton(num))
                .toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['7', '8', '9']
                .map((num) => _buildNumberButton(num))
                .toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const SizedBox(width: 80),
              _buildNumberButton('0'),
              _buildDeleteButton(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumberButton(String number) {
    return SizedBox(
      width: 80,
      height: 80,
      child: ElevatedButton(
        onPressed: () => _onNumberPressed(number),
        style: ElevatedButton.styleFrom(
          shape: const CircleBorder(),
          backgroundColor: Colors.white.withOpacity(0.2),
          foregroundColor: Colors.white,
        ),
        child: Text(
          number,
          style: const TextStyle(fontSize: 24),
        ),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return SizedBox(
      width: 80,
      height: 80,
      child: IconButton(
        onPressed: _onDeletePressed,
        icon: const Icon(Icons.backspace, color: Colors.white),
        iconSize: 28,
      ),
    );
  }

  Widget _buildPatternGrid() {
    return SizedBox(
      width: 300,
      height: 300,
      child: CustomPaint(
        painter: PatternPainter(_pattern),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: 9,
          itemBuilder: (context, index) {
            final isSelected = _pattern.contains(index);
            return GestureDetector(
              onTap: () => _onPatternDotTapped(index),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? Colors.white
                      : Colors.white.withOpacity(0.3),
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Colors.transparent,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class PatternPainter extends CustomPainter {
  final List<int> selectedDots;

  PatternPainter(this.selectedDots);

  @override
  void paint(Canvas canvas, Size size) {
    if (selectedDots.length < 2) return;

    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final dotSize = (size.width - 40) / 3;
    final dotRadius = dotSize / 2;

    for (int i = 0; i < selectedDots.length - 1; i++) {
      final fromIndex = selectedDots[i];
      final toIndex = selectedDots[i + 1];

      final fromRow = fromIndex ~/ 3;
      final fromCol = fromIndex % 3;
      final toRow = toIndex ~/ 3;
      final toCol = toIndex % 3;

      final fromX = fromCol * (dotSize + 20) + dotRadius + 20;
      final fromY = fromRow * (dotSize + 20) + dotRadius + 20;
      final toX = toCol * (dotSize + 20) + dotRadius + 20;
      final toY = toRow * (dotSize + 20) + dotRadius + 20;

      canvas.drawLine(
        Offset(fromX, fromY),
        Offset(toX, toY),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(PatternPainter oldDelegate) {
    return oldDelegate.selectedDots != selectedDots;
  }
}

