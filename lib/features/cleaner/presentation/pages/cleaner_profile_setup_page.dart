import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../../../core/models/user_model.dart';

class CleanerProfileSetupPage extends ConsumerStatefulWidget {
  const CleanerProfileSetupPage({super.key});

  @override
  ConsumerState<CleanerProfileSetupPage> createState() =>
      _CleanerProfileSetupPageState();
}

class _CleanerProfileSetupPageState
    extends ConsumerState<CleanerProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  final _bioController = TextEditingController();
  double _serviceRadius = 10.0;
  bool _isLoading = false;

  @override
  void dispose() {
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = ref.read(authStateProvider).value;
      if (user == null) throw Exception('User not authenticated');

      final updatedProfile = CleanerProfile(
        bio: _bioController.text.trim(),
        serviceRadiusMiles: _serviceRadius,
      );

      final updatedUser = user.copyWith(
        cleanerProfile: updatedProfile,
      );

      await ref.read(authNotifierProvider.notifier).updateUserProfile(updatedUser);

      if (mounted) {
        context.go('/cleaner/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Tell clients about yourself',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _bioController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Bio',
                hintText: 'Describe your experience and services...',
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please provide a bio';
                }
                if (value.length < 50) {
                  return 'Bio must be at least 50 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Service Radius: ${_serviceRadius.toInt()} miles',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Slider(
              value: _serviceRadius,
              min: 1,
              max: 50,
              divisions: 49,
              label: '${_serviceRadius.toInt()} miles',
              onChanged: (value) {
                setState(() {
                  _serviceRadius = value;
                });
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _handleSave,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save Profile'),
            ),
          ],
        ),
      ),
    );
  }
}
