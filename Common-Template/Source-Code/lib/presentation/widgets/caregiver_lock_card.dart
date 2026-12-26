import 'dart:math';
import 'package:flutter/material.dart';

/// Gentle math check preventing children from accidentally editing schedules.
class CaregiverLockCard extends StatefulWidget {
  const CaregiverLockCard({super.key, required this.onUnlocked});

  final VoidCallback onUnlocked;

  @override
  State<CaregiverLockCard> createState() => _CaregiverLockCardState();
}

class _CaregiverLockCardState extends State<CaregiverLockCard> {
  final TextEditingController _controller = TextEditingController();
  final Random _random = Random();
  late int _a;
  late int _b;
  String? _error;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  void _generate() {
    _a = 4 + _random.nextInt(6);
    _b = 3 + _random.nextInt(6);
    _controller.clear();
  }

  void _submit() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == _a + _b) {
      widget.onUnlocked();
    } else {
      setState(() {
        _error = 'Not quite — try this new one.';
        _generate();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: scheme.outline, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: scheme.primaryContainer,
                child: Icon(Icons.lock_outline_rounded, size: 30, color: scheme.primary),
              ),
              const SizedBox(height: 14),
              const Text(
                'Caregiver Check',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Solve this quick check to open editing tools:',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Text(
                '$_a + $_b = ?',
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: 'Answer',
                  errorText: _error,
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.lock_open_rounded, size: 18),
                  label: const Text('Unlock Caregiver Hub'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
