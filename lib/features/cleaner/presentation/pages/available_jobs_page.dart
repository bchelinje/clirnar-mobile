import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../../client/providers/job_provider.dart';
import '../../../client/repositories/job_repository.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/services/job_notification_helper.dart';
import '../../../../core/widgets/app_scaffold.dart';

class AvailableJobsPage extends ConsumerStatefulWidget {
  const AvailableJobsPage({super.key});

  @override
  ConsumerState<AvailableJobsPage> createState() => _AvailableJobsPageState();
}

class _AvailableJobsPageState extends ConsumerState<AvailableJobsPage> {
  String _searchQuery = '';
  JobType? _selectedJobType;
  JobPriority? _selectedPriority;
  int _currentPage = 0;
  final int _jobsPerPage = 10;
  double _radiusMiles = 10.0; // Default 10 miles radius

  List<JobModel> _filterJobs(List<JobModel> jobs) {
    var filtered = jobs.where((job) {
      final matchesSearch = _searchQuery.isEmpty ||
          job.address.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          job.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          job.clientName.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesJobType = _selectedJobType == null || job.jobType == _selectedJobType;
      final matchesPriority = _selectedPriority == null || job.priority == _selectedPriority;

      return matchesSearch && matchesJobType && matchesPriority;
    }).toList();

    return filtered;
  }

  List<JobModel> _paginateJobs(List<JobModel> jobs) {
    final startIndex = _currentPage * _jobsPerPage;
    final endIndex = (startIndex + _jobsPerPage).clamp(0, jobs.length);

    if (startIndex >= jobs.length) return [];
    return jobs.sublist(startIndex, endIndex);
  }

  void _resetFilters() {
    setState(() {
      _searchQuery = '';
      _selectedJobType = null;
      _selectedPriority = null;
      _radiusMiles = 10.0;
      _currentPage = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    final jobs = ref.watch(availableJobsProvider(''));

    return AppScaffold(
      currentRoute: '/cleaner/available-jobs',
      navItems: const [
        BottomNavItem(
          icon: Icons.work,
          label: 'My Jobs',
          route: '/cleaner/home',
        ),
        BottomNavItem(
          icon: Icons.search,
          label: 'Find Jobs',
          route: '/cleaner/available-jobs',
        ),
        BottomNavItem(
          icon: Icons.person,
          label: 'Profile',
          route: '/cleaner/profile',
        ),
      ],
      appBar: AppBar(
        title: const Text('Find Jobs'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/cleaner/home'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_off),
            onPressed: _resetFilters,
            tooltip: 'Clear filters',
          ),
        ],
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: jobs.when(
        data: (jobsList) {
          if (jobsList.isEmpty) {
            return const Center(
              child: Text('No available jobs at the moment'),
            );
          }

          final filteredJobs = _filterJobs(jobsList);
          final paginatedJobs = _paginateJobs(filteredJobs);
          final totalPages = (filteredJobs.length / _jobsPerPage).ceil();

          return Column(
            children: [
              // Search and filters
              Container(
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).colorScheme.surface,
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Search by location, client, or description...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  setState(() {
                                    _searchQuery = '';
                                    _currentPage = 0;
                                  });
                                },
                              )
                            : null,
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                          _currentPage = 0;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    // Job Type Filter - Horizontal Scrollable Chips
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Job Type',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ChoiceChip(
                                label: const Text('All Types'),
                                selected: _selectedJobType == null,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedJobType = null;
                                    _currentPage = 0;
                                  });
                                },
                              ),
                              const SizedBox(width: 8),
                              ...JobType.values.map((type) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(_getJobTypeLabel(type)),
                                    selected: _selectedJobType == type,
                                    onSelected: (selected) {
                                      setState(() {
                                        _selectedJobType = selected ? type : null;
                                        _currentPage = 0;
                                      });
                                    },
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Priority Filter - Horizontal Scrollable Chips
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Priority',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ChoiceChip(
                                label: const Text('All Priorities'),
                                selected: _selectedPriority == null,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedPriority = null;
                                    _currentPage = 0;
                                  });
                                },
                              ),
                              const SizedBox(width: 8),
                              ChoiceChip(
                                label: const Text('Instant'),
                                selected: _selectedPriority == JobPriority.instant,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedPriority = selected ? JobPriority.instant : null;
                                    _currentPage = 0;
                                  });
                                },
                              ),
                              const SizedBox(width: 8),
                              ChoiceChip(
                                label: const Text('Scheduled'),
                                selected: _selectedPriority == JobPriority.scheduled,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedPriority = selected ? JobPriority.scheduled : null;
                                    _currentPage = 0;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Radius Slider
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Search Radius',
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF14B8A6).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_radiusMiles.round()} miles',
                                style: const TextStyle(
                                  color: Color(0xFF14B8A6),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _radiusMiles,
                          min: 1,
                          max: 50,
                          divisions: 49,
                          label: '${_radiusMiles.round()} miles',
                          onChanged: (value) {
                            setState(() {
                              _radiusMiles = value;
                              _currentPage = 0;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Showing ${paginatedJobs.length} of ${filteredJobs.length} jobs',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              // Jobs list
              Expanded(
                child: filteredJobs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.work_off, size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text('No jobs match your filters'),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _resetFilters,
                              child: const Text('Clear filters'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: paginatedJobs.length,
                        itemBuilder: (context, index) {
                          final job = paginatedJobs[index];
                          return _AvailableJobCard(
                            job: job,
                            onAccept: () async {
                              // Show payment confirmation dialog
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Row(
                                    children: [
                                      Icon(Icons.payment, color: Theme.of(context).colorScheme.primary),
                                      const SizedBox(width: 8),
                                      const Expanded(child: Text('Payment Required')),
                                    ],
                                  ),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'To accept this job, you need to pay a platform access fee:',
                                        style: TextStyle(fontWeight: FontWeight.w500),
                                      ),
                                      const SizedBox(height: 16),
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF14B8A6).withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                            color: const Color(0xFF14B8A6).withOpacity(0.3),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text(
                                              'Access Fee',
                                              style: TextStyle(fontSize: 16),
                                            ),
                                            Text(
                                              '£10.00',
                                              style: TextStyle(
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                                color: Theme.of(context).colorScheme.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        '✓ One-time payment per job\n'
                                        '✓ Client will review your application\n'
                                        '✓ Get full job details after payment\n'
                                        '✓ Secure payment via Stripe',
                                        style: TextStyle(fontSize: 13, height: 1.6),
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: () => Navigator.pop(context, true),
                                      icon: const Icon(Icons.payment, size: 18),
                                      label: const Text('Pay £10 & Accept'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF14B8A6),
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm != true) return;

                              // TODO: Implement Stripe payment flow
                              // For now, showing a placeholder message
                              if (!context.mounted) return;

                              final proceedWithoutPayment = await showDialog<bool>(
                                context: context,
                                barrierDismissible: false,
                                builder: (context) => AlertDialog(
                                  title: Row(
                                    children: [
                                      Icon(Icons.developer_mode, color: Theme.of(context).colorScheme.primary),
                                      const SizedBox(width: 8),
                                      const Expanded(child: Text('Testing Mode')),
                                    ],
                                  ),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.shade50,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: Colors.orange.shade200),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.warning_amber, color: Colors.orange),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                'Stripe payment will be integrated here',
                                                style: TextStyle(color: Colors.orange.shade900),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'For testing purposes, you can proceed without payment.\n\n'
                                        'In production, you\'ll be charged £10.00 before accepting the job.',
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: () => Navigator.pop(context, true),
                                      icon: const Icon(Icons.check_circle, size: 18),
                                      label: const Text('Proceed (Testing)'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF14B8A6),
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              );

                              if (proceedWithoutPayment != true) return;
                              if (!context.mounted) return;

                              // Show loading dialog
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (context) => const Center(
                                  child: Card(
                                    child: Padding(
                                      padding: EdgeInsets.all(20),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          CircularProgressIndicator(),
                                          SizedBox(height: 16),
                                          Text('Accepting job...'),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );

                              try {
                                final repository = ref.read(jobRepositoryProvider);
                                await repository.acceptJob(
                                  job.id,
                                  user!.id,
                                  user.fullName,
                                  user.email,
                                  user.phoneNumber,
                                );

                                // Send notification to client
                                await JobNotificationHelper().notifyClientCleanerAccepted(
                                  clientId: job.clientId,
                                  jobId: job.id,
                                  cleanerName: user.fullName,
                                  jobType: _getJobTypeLabel(job.jobType),
                                );

                                if (context.mounted) {
                                  // Close loading dialog
                                  Navigator.pop(context);

                                  // Show success dialog
                                  await showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (context) => AlertDialog(
                                      title: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF14B8A6),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.check, color: Colors.white, size: 24),
                                          ),
                                          const SizedBox(width: 12),
                                          const Expanded(child: Text('Job Accepted!')),
                                        ],
                                      ),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'You\'ve successfully accepted this job!',
                                            style: TextStyle(fontWeight: FontWeight.w500),
                                          ),
                                          const SizedBox(height: 16),
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: Colors.blue.shade50,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Column(
                                              children: [
                                                Row(
                                                  children: [
                                                    const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                      child: Text(
                                                        'What happens next?',
                                                        style: TextStyle(
                                                          color: Colors.blue.shade900,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  '1. Client will review your application\n'
                                                  '2. You\'ll be notified when approved\n'
                                                  '3. Check "My Jobs" for updates',
                                                  style: TextStyle(color: Colors.blue.shade900, fontSize: 13),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                            context.go('/cleaner/home');
                                          },
                                          child: const Text('Go to My Jobs'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () => Navigator.pop(context),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF14B8A6),
                                            foregroundColor: Colors.white,
                                          ),
                                          child: const Text('Continue Browsing'),
                                        ),
                                      ],
                                    ),
                                  );

                                  ref.invalidate(availableJobsProvider(''));
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  // Close loading dialog
                                  Navigator.pop(context);

                                  // Show error dialog
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Row(
                                        children: [
                                          const Icon(Icons.error_outline, color: Colors.red),
                                          const SizedBox(width: 8),
                                          const Expanded(child: Text('Error')),
                                        ],
                                      ),
                                      content: Text('Failed to accept job: $e'),
                                      actions: [
                                        ElevatedButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text('OK'),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                              }
                            },
                          );
                        },
                      ),
              ),
              // Pagination
              if (totalPages > 1)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    border: Border(
                      top: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: _currentPage > 0
                            ? () => setState(() => _currentPage--)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Page ${_currentPage + 1} of $totalPages',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: _currentPage < totalPages - 1
                            ? () => setState(() => _currentPage++)
                            : null,
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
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

class _AvailableJobCard extends StatelessWidget {
  final JobModel job;
  final VoidCallback onAccept;

  const _AvailableJobCard({
    required this.job,
    required this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _getJobTypeLabel(job.jobType),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  '£${job.suggestedPrice.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    job.address,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${job.requestedDate.toLocal()}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.timer, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${job.estimatedDurationMinutes} minutes',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            if (job.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                job.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onAccept,
                child: const Text('Accept Job'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getJobTypeLabel(JobType type) {
    switch (type) {
      case JobType.home:
        return 'Home Cleaning';
      case JobType.office:
        return 'Office Cleaning';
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
