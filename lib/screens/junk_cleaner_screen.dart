import 'package:flutter/material.dart';

class JunkCleanerScreen extends StatefulWidget {
  const JunkCleanerScreen({super.key});

  @override
  State<JunkCleanerScreen> createState() => _JunkCleanerScreenState();
}

class _JunkCleanerScreenState extends State<JunkCleanerScreen> {
  bool _isScanning = false;
  bool _isCleaning = false;
  Map<String, double> _junkData = {};

  @override
  void initState() {
    super.initState();
    _loadJunkData();
  }

  void _loadJunkData() {
    // Simulated junk data
    setState(() {
      _junkData = {
        'App Cache': 125.5,
        'Ad Junk': 45.2,
        'Similar Photos': 89.3,
        'Large Videos': 234.7,
        'Screenshots': 12.8,
      };
    });
  }

  Future<void> _scanJunk() async {
    setState(() {
      _isScanning = true;
    });

    // Simulate scanning
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isScanning = false;
    });
  }

  Future<void> _cleanJunk() async {
    setState(() {
      _isCleaning = true;
    });

    // Simulate cleaning
    await Future.delayed(const Duration(seconds: 3));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Junk files cleaned successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }

    setState(() {
      _isCleaning = false;
      _junkData = {};
    });
  }

  double get _totalJunkSize {
    return _junkData.values.fold(0.0, (sum, size) => sum + size);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Junk Cleaner'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildScanButton(),
            const SizedBox(height: 24),
            if (_junkData.isNotEmpty) ...[
              _buildJunkList(),
              const SizedBox(height: 24),
              _buildCleanButton(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.cleaning_services,
              size: 60,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(height: 16),
            const Text(
              'Free Up Space',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _junkData.isEmpty
                  ? 'Scan to find junk files'
                  : '${_totalJunkSize.toStringAsFixed(1)} MB can be freed',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: _isScanning ? null : _scanJunk,
        icon: _isScanning
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.search),
        label: Text(_isScanning ? 'Scanning...' : 'Scan for Junk Files'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildJunkList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Junk Files Found',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ..._junkData.entries.map((entry) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(
                _getIconForType(entry.key),
                color: Theme.of(context).primaryColor,
              ),
              title: Text(entry.key),
              trailing: Text(
                '${entry.value.toStringAsFixed(1)} MB',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildCleanButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: _isCleaning ? null : _cleanJunk,
        icon: _isCleaning
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.delete_sweep),
        label: Text(_isCleaning ? 'Cleaning...' : 'Clean Junk Files'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'App Cache':
        return Icons.cached;
      case 'Ad Junk':
        return Icons.ads_click;
      case 'Similar Photos':
        return Icons.photo;
      case 'Large Videos':
        return Icons.video_library;
      case 'Screenshots':
        return Icons.screenshot;
      default:
        return Icons.file_present;
    }
  }
}

