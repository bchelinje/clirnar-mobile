import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../providers/job_provider.dart';
import '../../../../core/models/job_model.dart';

String _formatDateTime(DateTime dateTime) {
  return DateFormat('MMM dd, yyyy • hh:mm a').format(dateTime);
}

class JobDetailsPage extends ConsumerWidget {
  final String jobId;

  const JobDetailsPage({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobAsync = ref.watch(jobDetailsProvider(jobId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Details'),
      ),
      body: jobAsync.when(
        data: (job) {
          if (job == null) {
            return const Center(child: Text('Job not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Job Details',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),

                // Waiting for Approval Banner (for cleaners)
                if (job.status == JobStatus.pendingApproval && job.cleanerId != null) ...[
                  Card(
                    color: Colors.purple.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.hourglass_empty, color: Colors.purple.shade700),
                              const SizedBox(width: 8),
                              Text(
                                'Waiting for Client Approval',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: Colors.purple.shade900,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'The client is reviewing your application. You\'ll be notified once they approve you to start this job.',
                            style: TextStyle(color: Colors.purple.shade800),
                          ),
                          const SizedBox(height: 12),
                          const Divider(),
                          const SizedBox(height: 8),
                          Text(
                            'Client Contact Information',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: Colors.purple.shade900,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8),
                          _DetailRow(
                            icon: Icons.person,
                            label: 'Name',
                            value: job.clientName,
                          ),
                          if (job.clientEmail != null)
                            _DetailRow(
                              icon: Icons.email,
                              label: 'Email',
                              value: job.clientEmail!,
                            ),
                          if (job.clientPhone != null)
                            _DetailRow(
                              icon: Icons.phone,
                              label: 'Phone',
                              value: job.clientPhone!,
                            ),
                          const SizedBox(height: 8),
                          Text(
                            'Feel free to contact the client to discuss job details while waiting for approval.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontStyle: FontStyle.italic,
                                  color: Colors.purple.shade700,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Job Details Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StatusChip(status: job.status),
                        const Divider(height: 24),
                        _DetailRow(
                          icon: Icons.location_on,
                          label: 'Address',
                          value: job.address,
                        ),
                        _DetailRow(
                          icon: Icons.calendar_today,
                          label: 'Date',
                          value: '${job.requestedDate.toLocal()}',
                        ),
                        _DetailRow(
                          icon: Icons.access_time,
                          label: 'Time',
                          value: job.requestedTime,
                        ),
                        _DetailRow(
                          icon: Icons.attach_money,
                          label: 'Price',
                          value: job.showPriceToCleaners || job.cleanerId != null
                              ? '£${job.suggestedPrice.toStringAsFixed(2)}'
                              : '£••••',
                        ),
                        if (job.description.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            'Description',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(job.description),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Timeline Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.timeline, color: Color(0xFF14B8A6)),
                            const SizedBox(width: 8),
                            Text(
                              'Job Timeline',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _TimelineItem(
                          icon: Icons.add_circle,
                          title: 'Job Posted',
                          subtitle: _formatDateTime(job.createdAt),
                          isCompleted: true,
                          isFirst: true,
                        ),
                        if (job.acceptedAt != null)
                          _TimelineItem(
                            icon: Icons.check_circle,
                            title: 'Cleaner Accepted',
                            subtitle: _formatDateTime(job.acceptedAt!),
                            isCompleted: true,
                          ),
                        if (job.approvedAt != null)
                          _TimelineItem(
                            icon: Icons.verified,
                            title: 'Client Approved',
                            subtitle: _formatDateTime(job.approvedAt!),
                            isCompleted: true,
                          ),
                        if (job.status == JobStatus.inProgress)
                          _TimelineItem(
                            icon: Icons.work,
                            title: 'Job In Progress',
                            subtitle: 'Currently being cleaned',
                            isCompleted: true,
                          ),
                        if (job.completedAt != null)
                          _TimelineItem(
                            icon: Icons.done_all,
                            title: 'Job Completed',
                            subtitle: _formatDateTime(job.completedAt!),
                            isCompleted: true,
                            isLast: true,
                          ),
                        if (job.cancelledAt != null)
                          _TimelineItem(
                            icon: Icons.cancel,
                            title: 'Job Cancelled',
                            subtitle: _formatDateTime(job.cancelledAt!),
                            isCompleted: true,
                            isLast: true,
                            color: Colors.red,
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Reviews Section (if job is completed)
                if (job.status == JobStatus.completed) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber),
                              const SizedBox(width: 8),
                              Text(
                                'Reviews',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.rate_review_outlined,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'No reviews yet',
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: Colors.grey,
                                      ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    // TODO: Implement review dialog
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Review feature coming soon!'),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.edit),
                                  label: const Text('Write a Review'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Messages/Notifications Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.message, color: Color(0xFF14B8A6)),
                            const SizedBox(width: 8),
                            Text(
                              'Messages',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.chat_bubble_outline,
                                size: 48,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No messages yet',
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: Colors.grey,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Start a conversation about this job',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () {
                                  // TODO: Implement messaging
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Messaging feature coming soon!'),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.send),
                                label: const Text('Send Message'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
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

class _TimelineItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isCompleted;
  final bool isFirst;
  final bool isLast;
  final Color? color;

  const _TimelineItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isCompleted = false,
    this.isFirst = false,
    this.isLast = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final itemColor = color ?? const Color(0xFF14B8A6);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline indicator
        SizedBox(
          width: 40,
          child: Column(
            children: [
              if (!isFirst)
                Container(
                  width: 2,
                  height: 20,
                  color: isCompleted ? itemColor : Colors.grey.shade300,
                ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isCompleted ? itemColor : Colors.grey.shade300,
                  shape: BoxShape.circle,
                  boxShadow: [
                    if (isCompleted)
                      BoxShadow(
                        color: itemColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                  ],
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: Colors.white,
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 20,
                  color: isCompleted ? itemColor : Colors.grey.shade300,
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isCompleted ? itemColor : Colors.grey,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
