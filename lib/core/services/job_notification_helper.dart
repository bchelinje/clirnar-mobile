import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification_service.dart';
import '../models/job_model.dart';

class JobNotificationHelper {
  static final JobNotificationHelper _instance = JobNotificationHelper._internal();
  factory JobNotificationHelper() => _instance;
  JobNotificationHelper._internal();

  final NotificationService _notificationService = NotificationService();

  // Notify client when cleaner accepts job (pending approval)
  Future<void> notifyClientCleanerAccepted({
    required String clientId,
    required String jobId,
    required String cleanerName,
    required String jobType,
  }) async {
    await _notificationService.sendJobStatusNotification(
      recipientUserId: clientId,
      jobId: jobId,
      title: '👤 New Cleaner Application!',
      body: '$cleanerName wants to accept your $jobType job. Review and approve now!',
      data: {
        'screen': 'client_dashboard',
        'status': 'pending_approval',
      },
    );
  }

  // Notify cleaner when client approves
  Future<void> notifyCleanerApproved({
    required String cleanerId,
    required String jobId,
    required String jobType,
    required DateTime requestedDate,
  }) async {
    final dateStr = '${requestedDate.day}/${requestedDate.month}/${requestedDate.year}';

    await _notificationService.sendJobStatusNotification(
      recipientUserId: cleanerId,
      jobId: jobId,
      title: '✅ Job Approved!',
      body: 'You\'ve been approved for the $jobType job on $dateStr. Get ready to start!',
      data: {
        'screen': 'cleaner_jobs',
        'status': 'approved',
      },
    );
  }

  // Notify cleaner when client rejects
  Future<void> notifyCleanerRejected({
    required String cleanerId,
    required String jobId,
    required String jobType,
  }) async {
    await _notificationService.sendJobStatusNotification(
      recipientUserId: cleanerId,
      jobId: jobId,
      title: '❌ Application Not Accepted',
      body: 'The client chose a different cleaner for the $jobType job.',
      data: {
        'screen': 'available_jobs',
        'status': 'rejected',
      },
    );
  }

  // Notify client when job is completed
  Future<void> notifyClientJobCompleted({
    required String clientId,
    required String jobId,
    required String cleanerName,
    required String jobType,
  }) async {
    await _notificationService.sendJobStatusNotification(
      recipientUserId: clientId,
      jobId: jobId,
      title: '🎉 Job Completed!',
      body: '$cleanerName has completed your $jobType job. Please review!',
      data: {
        'screen': 'client_dashboard',
        'status': 'completed',
      },
    );
  }

  // Notify cleaner when job starts soon (1 hour before)
  Future<void> notifyCleanerJobStartingSoon({
    required String cleanerId,
    required String jobId,
    required String jobType,
    required String address,
  }) async {
    await _notificationService.sendJobStatusNotification(
      recipientUserId: cleanerId,
      jobId: jobId,
      title: '⏰ Job Starting Soon!',
      body: 'Your $jobType job at $address starts in 1 hour.',
      data: {
        'screen': 'job_details',
        'status': 'starting_soon',
      },
    );
  }

  // Notify client when new cleaners are available in their area
  Future<void> notifyClientNewCleanersAvailable({
    required String clientId,
    required String jobId,
  }) async {
    await _notificationService.sendJobStatusNotification(
      recipientUserId: clientId,
      jobId: jobId,
      title: '🔔 New Cleaners Available',
      body: 'New cleaners are now available in your area for your job!',
      data: {
        'screen': 'client_dashboard',
        'status': 'pending',
      },
    );
  }

  // Format job type for display
  String _formatJobType(String jobType) {
    switch (jobType) {
      case 'home':
        return 'Home Cleaning';
      case 'office':
        return 'Office Cleaning';
      case 'deepClean':
        return 'Deep Clean';
      case 'moveInOut':
        return 'Move In/Out';
      case 'postConstruction':
        return 'Post Construction';
      default:
        return 'Cleaning';
    }
  }

  // Listen to job status changes and send notifications
  void setupJobStatusListener(String jobId) {
    FirebaseFirestore.instance
        .collection('jobs')
        .doc(jobId)
        .snapshots()
        .listen((snapshot) {
      if (!snapshot.exists) return;

      final data = snapshot.data();
      if (data == null) return;

      final job = JobModel.fromFirestore(snapshot);

      // Handle different status transitions
      _handleJobStatusChange(job);
    });
  }

  void _handleJobStatusChange(JobModel job) {
    // This is called on every job update
    // We should track previous status to detect changes
    // For simplicity, we'll trigger notifications based on current status

    switch (job.status) {
      case JobStatus.pendingApproval:
        if (job.cleanerId != null && job.cleanerName != null) {
          notifyClientCleanerAccepted(
            clientId: job.clientId,
            jobId: job.id,
            cleanerName: job.cleanerName!,
            jobType: _formatJobType(job.jobType.name),
          );
        }
        break;

      case JobStatus.approved:
        if (job.cleanerId != null) {
          notifyCleanerApproved(
            cleanerId: job.cleanerId!,
            jobId: job.id,
            jobType: _formatJobType(job.jobType.name),
            requestedDate: job.requestedDate,
          );
        }
        break;

      case JobStatus.completed:
        if (job.cleanerName != null) {
          notifyClientJobCompleted(
            clientId: job.clientId,
            jobId: job.id,
            cleanerName: job.cleanerName!,
            jobType: _formatJobType(job.jobType.name),
          );
        }
        break;

      default:
        break;
    }
  }
}
