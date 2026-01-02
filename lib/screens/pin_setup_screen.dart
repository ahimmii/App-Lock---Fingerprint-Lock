import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'lock_screen.dart';

class PinSetupScreen extends StatefulWidget {
  final bool isFirstTime;
  
  const PinSetupScreen({super.key, this.isFirstTime = false});

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  String _pin = '';
  String _confirmPin = '';
  bool _isConfirming = false;

  void _onNumberPressed(String number) {
    if (_isConfirming) {
      if (_confirmPin.length < 6) {
        setState(() {
          _confirmPin += number;
        });
        if (_confirmPin.length == _pin.length) {
          _verifyPin();
        }
      }
    } else {
      if (_pin.length < 6) {
        setState(() {
          _pin += number;
        });
        if (_pin.length >= 4) {
          // Allow 4-6 digits
        }
      }
    }
  }

  void _onDeletePressed() {
    if (_isConfirming) {
      if (_confirmPin.isNotEmpty) {
        setState(() {
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
        });
      }
    } else {
      if (_pin.isNotEmpty) {
        setState(() {
          _pin = _pin.substring(0, _pin.length - 1);
        });
      }
    }
  }

  void _verifyPin() {
    if (_pin == _confirmPin) {
      _savePin();
    } else {
      _showError('PINs do not match. Please try again.');
      setState(() {
        _pin = '';
        _confirmPin = '';
        _isConfirming = false;
      });
    }
  }

  Future<void> _savePin() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.setPin(_pin);
    await authProvider.setLockType('pin');
    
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
    if (_pin.length >= 4) {
      setState(() {
        _isConfirming = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPin = _isConfirming ? _confirmPin : _pin;
    final pinLength = _isConfirming ? _confirmPin.length : _pin.length;
    final targetLength = _pin.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isConfirming ? 'Confirm PIN' : 'Create PIN'),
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
                      Icons.pin,
                      size: 80,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(height: 30),
                    Text(
                      _isConfirming
                          ? 'Confirm your PIN'
                          : 'Enter a 4-6 digit PIN',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        targetLength > 0 ? targetLength : 6,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index < pinLength
                                ? Theme.of(context).primaryColor
                                : Colors.grey[300],
                          ),
                        ),
                      ),
                    ),
                    if (!_isConfirming && _pin.length >= 4)
                      Padding(
                        padding: const EdgeInsets.only(top: 30),
                        child: ElevatedButton(
                          onPressed: _proceedToConfirm,
                          child: const Text('Continue'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            _buildNumpad(),
          ],
        ),
      ),
    );
  }

  Widget _buildNumpad() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['1', '2', '3'].map((num) => _buildNumberButton(num)).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['4', '5', '6'].map((num) => _buildNumberButton(num)).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['7', '8', '9'].map((num) => _buildNumberButton(num)).toList(),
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
        icon: const Icon(Icons.backspace),
        iconSize: 28,
      ),
    );
  }
}

