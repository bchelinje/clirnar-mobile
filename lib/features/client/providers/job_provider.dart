import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/job_model.dart';
import '../repositories/job_repository.dart';

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  return JobRepository(FirebaseFirestore.instance);
});

final clientJobsProvider = StreamProvider.family<List<JobModel>, String>(
  (ref, clientId) {
    final repository = ref.watch(jobRepositoryProvider);
    return repository.getClientJobs(clientId);
  },
);

final cleanerJobsProvider = StreamProvider.family<List<JobModel>, String>(
  (ref, cleanerId) {
    final repository = ref.watch(jobRepositoryProvider);
    return repository.getCleanerJobs(cleanerId);
  },
);

final availableJobsProvider = StreamProvider.family<List<JobModel>, String>(
  (ref, cleanerId) {
    final repository = ref.watch(jobRepositoryProvider);
    return repository.getAvailableJobs();
  },
);

final jobDetailsProvider = StreamProvider.family<JobModel?, String>(
  (ref, jobId) {
    final repository = ref.watch(jobRepositoryProvider);
    return repository.getJobById(jobId);
  },
);
