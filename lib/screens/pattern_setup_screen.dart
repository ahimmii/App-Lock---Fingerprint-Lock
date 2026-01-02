import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'lock_screen.dart';

class PatternSetupScreen extends StatefulWidget {
  final bool isFirstTime;
  
  const PatternSetupScreen({super.key, this.isFirstTime = false});

  @override
  State<PatternSetupScreen> createState() => _PatternSetupScreenState();
}

class _PatternSetupScreenState extends State<PatternSetupScreen> {
  List<int> _pattern = [];
  List<int> _confirmPattern = [];
  bool _isConfirming = false;

  void _onDotTapped(int index) {
    if (_isConfirming) {
      if (!_confirmPattern.contains(index)) {
        setState(() {
          _confirmPattern.add(index);
        });
        if (_confirmPattern.length == _pattern.length) {
          _verifyPattern();
        }
      }
    } else {
      if (!_pattern.contains(index)) {
        setState(() {
          _pattern.add(index);
        });
      }
    }
  }

  void _verifyPattern() {
    if (_pattern.length == _confirmPattern.length &&
        _pattern.every((dot) => _confirmPattern.contains(dot)) &&
        _confirmPattern.every((dot) => _pattern.contains(dot))) {
      _savePattern();
    } else {
      _showError('Patterns do not match. Please try again.');
      setState(() {
        _pattern = [];
        _confirmPattern = [];
        _isConfirming = false;
      });
    }
  }

  Future<void> _savePattern() async {
    if (_pattern.length < 4) {
      _showError('Pattern must have at least 4 dots');
      setState(() {
        _pattern = [];
        _confirmPattern = [];
        _isConfirming = false;
      });
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.setPattern(_pattern);
    await authProvider.setLockType('pattern');
    
    if (mounted) {
      if (widget.isFirstTime) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => LockScreen()),
        );
      } else {
        Navigator.of(context).pop(true);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _proceedToConfirm() {
    if (_pattern.length >= 4) {
      setState(() {
        _isConfirming = true;
      });
    }
  }

  void _clearPattern() {
    setState(() {
      if (_isConfirming) {
        _confirmPattern = [];
      } else {
        _pattern = [];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentPattern = _isConfirming ? _confirmPattern : _pattern;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isConfirming ? 'Confirm Pattern' : 'Create Pattern'),
        actions: [
          if (currentPattern.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: _clearPattern,
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.gesture,
                      size: 80,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(height: 30),
                    Text(
                      _isConfirming
                          ? 'Confirm your pattern'
                          : 'Draw a pattern (at least 4 dots)',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 50),
                    _buildPatternGrid(currentPattern),
                    const SizedBox(height: 30),
                    if (!_isConfirming && _pattern.length >= 4)
                      ElevatedButton(
                        onPressed: _proceedToConfirm,
                        child: const Text('Continue'),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatternGrid(List<int> selectedDots) {
    return SizedBox(
      width: 300,
      height: 300,
      child: CustomPaint(
        painter: PatternPainter(selectedDots),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: 9,
          itemBuilder: (context, index) {
            final isSelected = selectedDots.contains(index);
            return GestureDetector(
              onTap: () => _onDotTapped(index),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? Theme.of(context).primaryColor
                      : Colors.grey[300]!,
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).primaryColor
                        : Colors.grey[400]!,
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
                          ? Colors.white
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
      ..color = Colors.blue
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

