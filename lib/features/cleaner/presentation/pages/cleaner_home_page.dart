import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../../client/providers/job_provider.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/gradient_button.dart';

class CleanerHomePage extends ConsumerWidget {
  const CleanerHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final jobs = ref.watch(cleanerJobsProvider(user?.id ?? ''));

    return AppScaffold(
      currentRoute: '/cleaner/home',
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
        title: const Text('My Jobs'),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: const Text(
                      '3',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
            onPressed: () => context.push('/notifications'),
          ),
        ],
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      floatingActionButton: GradientIconButton(
        icon: Icons.search,
        size: 64,
        onPressed: () {
          context.push('/cleaner/available-jobs');
        },
      ),
      body: jobs.when(
        data: (jobsList) {
          if (jobsList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.work_outline,
                    size: 100,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No active jobs',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Browse available jobs to get started',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.push('/cleaner/available-jobs');
                    },
                    icon: const Icon(Icons.search),
                    label: const Text('Browse Jobs'),
                  ),
                ],
              ),
            );
          }

          // Separate jobs into pending approval and others
          final pendingApprovalJobs = jobsList
              .where((job) => job.status == JobStatus.pendingApproval)
              .toList();
          final otherJobs = jobsList
              .where((job) => job.status != JobStatus.pendingApproval)
              .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Pending Approval Section
              if (pendingApprovalJobs.isNotEmpty) ...[
                Text(
                  '⏳ Awaiting Client Approval (${pendingApprovalJobs.length})',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                ),
                const SizedBox(height: 12),
                ...pendingApprovalJobs.map((job) => _CleanerJobCard(
                      job: job,
                      isPendingApproval: true,
                    )),
                const SizedBox(height: 24),
                Text(
                  'All Jobs',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
              ],
              // Other Jobs
              ...otherJobs.map((job) => _CleanerJobCard(job: job)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}

class _CleanerJobCard extends StatelessWidget {
  final JobModel job;
  final bool isPendingApproval;

  const _CleanerJobCard({
    required this.job,
    this.isPendingApproval = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isPendingApproval ? Colors.purple.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isPendingApproval ? Colors.purple.shade200 : Colors.grey.shade200,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isPendingApproval
                ? Colors.purple.withOpacity(0.1)
                : Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            context.push('/cleaner/job/${job.id}');
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _StatusChip(status: job.status),
                    const Spacer(),
                    Text(
                      '£${job.suggestedPrice.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _getJobTypeLabel(job.jobType),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        job.address,
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_formatDate(job.requestedDate)} • ${job.requestedTime}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      job.clientName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
                if (isPendingApproval) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.purple.shade300,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.purple, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'The client is reviewing your application. You\'ll be notified once they approve.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.purple.shade900,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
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

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _StatusChip extends StatelessWidget {
  final JobStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _getStatusConfig(status);
    return Chip(
      label: Text(config.label),
      backgroundColor: config.color,
      labelStyle: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  _StatusConfig _getStatusConfig(JobStatus status) {
    switch (status) {
      case JobStatus.pending:
        return _StatusConfig('Pending', Colors.orange);
      case JobStatus.matched:
        return _StatusConfig('Matched', Colors.blue);
      case JobStatus.accepted:
        return _StatusConfig('Accepted', Colors.green);
      case JobStatus.pendingApproval:
        return _StatusConfig('Awaiting Approval', Colors.purple);
      case JobStatus.approved:
        return _StatusConfig('Approved', const Color(0xFF14B8A6));
      case JobStatus.inProgress:
        return _StatusConfig('In Progress', Colors.blue);
      case JobStatus.completed:
        return _StatusConfig('Completed', Colors.green);
      case JobStatus.cancelled:
        return _StatusConfig('Cancelled', Colors.red);
      case JobStatus.disputed:
        return _StatusConfig('Disputed', Colors.deepOrange);
    }
  }
}

class _StatusConfig {
  final String label;
  final Color color;

  _StatusConfig(this.label, this.color);
}
