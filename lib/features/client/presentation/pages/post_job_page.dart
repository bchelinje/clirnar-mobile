import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/models/job_model.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/services/postcode_service.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../repositories/job_repository.dart';
import '../../providers/job_provider.dart';
import '../widgets/postcode_autocomplete.dart';

class PostJobPage extends ConsumerStatefulWidget {
  const PostJobPage({super.key});

  @override
  ConsumerState<PostJobPage> createState() => _PostJobPageState();
}

class _PostJobPageState extends ConsumerState<PostJobPage> {
  final _formKey = GlobalKey<FormState>();
  final _postcodeController = TextEditingController();
  final _addressLine1Controller = TextEditingController();
  final _addressLine2Controller = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  JobType _selectedJobType = JobType.home;
  JobPriority _selectedPriority = JobPriority.scheduled;
  DateTime _selectedDate = DateTime.now();
  String _selectedTime = '09:00 AM - 12:00 PM';
  int _estimatedDuration = 120;
  bool _showPriceToCleaners = true;
  bool _isLoading = false;
  GeoLocation? _location;

  final List<String> _timeSlots = [
    '06:00 AM - 09:00 AM',
    '09:00 AM - 12:00 PM',
    '12:00 PM - 03:00 PM',
    '03:00 PM - 06:00 PM',
    '06:00 PM - 09:00 PM',
  ];

  @override
  void dispose() {
    _postcodeController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a valid UK postcode')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = ref.read(authStateProvider).value;
      if (user == null) throw Exception('User not authenticated');

      // Build full address
      final addressParts = <String>[];
      if (_addressLine1Controller.text.trim().isNotEmpty) {
        addressParts.add(_addressLine1Controller.text.trim());
      }
      if (_addressLine2Controller.text.trim().isNotEmpty) {
        addressParts.add(_addressLine2Controller.text.trim());
      }
      addressParts.add(_postcodeController.text.trim());
      final fullAddress = addressParts.join(', ');

      final job = JobModel(
        id: '',
        clientId: user.id,
        clientName: user.fullName,
        clientEmail: user.email,
        clientPhone: user.phoneNumber,
        jobType: _selectedJobType,
        status: JobStatus.pending,
        priority: _selectedPriority,
        address: fullAddress,
        postcode: _postcodeController.text.trim(),
        addressLine1: _addressLine1Controller.text.trim().isNotEmpty
            ? _addressLine1Controller.text.trim()
            : null,
        addressLine2: _addressLine2Controller.text.trim().isNotEmpty
            ? _addressLine2Controller.text.trim()
            : null,
        location: _location!,
        requestedDate: _selectedDate,
        requestedTime: _selectedTime,
        estimatedDurationMinutes: _estimatedDuration,
        suggestedPrice: double.parse(_priceController.text),
        showPriceToCleaners: _showPriceToCleaners,
        description: _descriptionController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final jobRepository = ref.read(jobRepositoryProvider);
      await jobRepository.createJob(job);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job posted successfully!')),
        );
        context.go('/client/home');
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
    return AppScaffold(
      currentRoute: '/client/post-job',
      navItems: const [
        BottomNavItem(
          icon: Icons.cleaning_services,
          label: 'My Jobs',
          route: '/client/home',
        ),
        BottomNavItem(
          icon: Icons.add_circle,
          label: 'Post Job',
          route: '/client/post-job',
        ),
        BottomNavItem(
          icon: Icons.person,
          label: 'Profile',
          route: '/client/profile',
        ),
      ],
      appBar: AppBar(
        title: const Text('Post a Job'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/client/home'),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Job Type',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: JobType.values.map((type) {
                final isSelected = _selectedJobType == type;
                return ChoiceChip(
                  label: Text(_getJobTypeLabel(type)),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedJobType = type;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text(
              'Priority',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Instant'),
                    selected: _selectedPriority == JobPriority.instant,
                    onSelected: (selected) {
                      setState(() {
                        _selectedPriority = JobPriority.instant;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Scheduled'),
                    selected: _selectedPriority == JobPriority.scheduled,
                    onSelected: (selected) {
                      setState(() {
                        _selectedPriority = JobPriority.scheduled;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Address',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            PostcodeAutocomplete(
              controller: _postcodeController,
              onPostcodeSelected: (postcodeResult) {
                setState(() {
                  _location = GeoLocation(
                    latitude: postcodeResult.latitude,
                    longitude: postcodeResult.longitude,
                  );
                });
              },
              label: 'UK Postcode *',
              hint: 'e.g., SW1A 1AA',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressLine1Controller,
              decoration: const InputDecoration(
                labelText: 'Address Line 1',
                hintText: 'Street number and name',
                prefixIcon: Icon(Icons.home),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressLine2Controller,
              decoration: const InputDecoration(
                labelText: 'Address Line 2 (Optional)',
                hintText: 'Apartment, suite, unit, etc.',
                prefixIcon: Icon(Icons.apartment),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date'),
              subtitle: Text(DateFormat('MMM dd, yyyy').format(_selectedDate)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _selectDate,
            ),
            const Divider(),
            DropdownButtonFormField<String>(
              value: _selectedTime,
              decoration: const InputDecoration(
                labelText: 'Time Slot',
                prefixIcon: Icon(Icons.access_time),
              ),
              items: _timeSlots.map((slot) {
                return DropdownMenuItem(
                  value: slot,
                  child: Text(slot),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedTime = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              value: _estimatedDuration,
              decoration: const InputDecoration(
                labelText: 'Estimated Duration',
                prefixIcon: Icon(Icons.timer),
              ),
              items: const [
                DropdownMenuItem(value: 60, child: Text('1 hour')),
                DropdownMenuItem(value: 120, child: Text('2 hours')),
                DropdownMenuItem(value: 180, child: Text('3 hours')),
                DropdownMenuItem(value: 240, child: Text('4 hours')),
                DropdownMenuItem(value: 300, child: Text('5+ hours')),
              ],
              onChanged: (value) {
                setState(() {
                  _estimatedDuration = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Your Budget',
                prefixIcon: Icon(Icons.attach_money),
                hintText: '0.00',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a price';
                }
                final price = double.tryParse(value);
                if (price == null || price <= 0) {
                  return 'Please enter a valid price';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Job Description',
                hintText: 'Describe what needs to be cleaned...',
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please provide a description';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Card(
              color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
              child: CheckboxListTile(
                title: const Text('Show price to cleaners'),
                subtitle: const Text(
                  'When unchecked, cleaners won\'t see the job price until after they pay the £10 access fee',
                  style: TextStyle(fontSize: 12),
                ),
                value: _showPriceToCleaners,
                onChanged: (value) {
                  setState(() {
                    _showPriceToCleaners = value ?? true;
                  });
                },
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Post Job'),
            ),
          ],
        ),
      ),
    );
  }

  String _getJobTypeLabel(JobType type) {
    switch (type) {
      case JobType.home:
        return 'Home';
      case JobType.office:
        return 'Office';
      case JobType.deepClean:
        return 'Deep Clean';
      case JobType.moveInOut:
        return 'Move In/Out';
      case JobType.postConstruction:
        return 'Post Construction';
      case JobType.other:
        return 'Other';
    }
  }
}
