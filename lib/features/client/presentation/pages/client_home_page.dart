import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../providers/job_provider.dart';
import '../../../../core/models/job_model.dart';
import '../../../../core/services/job_notification_helper.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/app_scaffold.dart';

class ClientHomePage extends ConsumerWidget {
  const ClientHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final jobs = ref.watch(clientJobsProvider(user?.id ?? ''));

    return AppScaffold(
      currentRoute: '/client/home',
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
                      '2',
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
        icon: Icons.add,
        size: 64,
        onPressed: () {
          context.push('/client/post-job');
        },
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(clientJobsProvider(user?.id ?? ''));
        },
        child: jobs.when(
          data: (jobsList) {
            if (jobsList.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cleaning_services_outlined,
                      size: 100,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No jobs yet',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Post your first cleaning job',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.push('/client/post-job');
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Post a Job'),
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
                    '👤 Awaiting Your Approval (${pendingApprovalJobs.length})',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                  ),
                  const SizedBox(height: 12),
                  ...pendingApprovalJobs.map((job) => _JobCard(
                        job: job,
                        showApprovalActions: true,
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
                ...otherJobs.map((job) => _JobCard(job: job)),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Text('Error: $error'),
          ),
        ),
      ),
    );
  }
}

class _JobCard extends ConsumerStatefulWidget {
  final JobModel job;
  final bool showApprovalActions;

  const _JobCard({required this.job, this.showApprovalActions = false});

  @override
  ConsumerState<_JobCard> createState() => _JobCardState();
}

class _JobCardState extends ConsumerState<_JobCard> {
  bool _isLoading = false;

  Future<void> _approveJob() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance.collection('jobs').doc(widget.job.id).update({
        'status': 'approved',
        'approvedAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });

      // Send notification to cleaner
      if (widget.job.cleanerId != null) {
        await JobNotificationHelper().notifyCleanerApproved(
          cleanerId: widget.job.cleanerId!,
          jobId: widget.job.id,
          jobType: _formatJobType(widget.job.jobType),
          requestedDate: widget.job.requestedDate,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Cleaner approved! They\'ve been notified.'),
            backgroundColor: Colors.teal,
          ),
        );
        ref.invalidate(clientJobsProvider(widget.job.clientId));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _rejectJob() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Cleaner'),
        content: const Text('Are you sure you want to reject this cleaner? The job will go back to pending.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final cleanerId = widget.job.cleanerId;

    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance.collection('jobs').doc(widget.job.id).update({
        'status': 'pending',
        'cleanerId': null,
        'cleanerName': null,
        'cleanerEmail': null,
        'cleanerPhone': null,
        'acceptedAt': null,
        'updatedAt': Timestamp.now(),
      });

      // Send notification to cleaner
      if (cleanerId != null) {
        await JobNotificationHelper().notifyCleanerRejected(
          cleanerId: cleanerId,
          jobId: widget.job.id,
          jobType: _formatJobType(widget.job.jobType),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cleaner rejected. Job is back to pending.')),
        );
        ref.invalidate(clientJobsProvider(widget.job.clientId));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatJobType(JobType type) {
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

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: widget.showApprovalActions ? Colors.purple.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.showApprovalActions
              ? Colors.purple.shade200
              : Colors.grey.shade200,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.showApprovalActions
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
            context.push('/client/job/${widget.job.id}');
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _StatusChip(status: widget.job.status),
                  const Spacer(),
                  Text(
                    '£${widget.job.suggestedPrice.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _getJobTypeLabel(widget.job.jobType),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.job.address,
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
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_formatDate(widget.job.requestedDate)} • ${widget.job.requestedTime}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              if (widget.job.cleanerName != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      child: Text(widget.job.cleanerName![0]),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.job.cleanerName!,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          if (widget.showApprovalActions && widget.job.cleanerEmail != null)
                            Text(
                              widget.job.cleanerEmail!,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
              // Approval Actions
              if (widget.showApprovalActions) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _rejectJob,
                        icon: const Icon(Icons.close, size: 18),
                        label: const Text('Reject'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GradientButton(
                        text: 'Approve',
                        icon: Icons.check,
                        onPressed: _isLoading ? null : _approveJob,
                        isLoading: _isLoading,
                        fullWidth: true,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    ));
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
        return _StatusConfig('Pending Approval', Colors.purple);
      case JobStatus.approved:
        return _StatusConfig('Approved', Colors.teal);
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
