import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/job_model.dart';

class JobRepository {
  final FirebaseFirestore _firestore;

  JobRepository(this._firestore);

  Stream<List<JobModel>> getClientJobs(String clientId) {
    return _firestore
        .collection('jobs')
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => JobModel.fromFirestore(doc)).toList();
    });
  }

  Stream<List<JobModel>> getCleanerJobs(String cleanerId) {
    return _firestore
        .collection('jobs')
        .where('cleanerId', isEqualTo: cleanerId)
        .orderBy('requestedDate', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => JobModel.fromFirestore(doc)).toList();
    });
  }

  Stream<List<JobModel>> getAvailableJobs() {
    return _firestore
        .collection('jobs')
        .where('status', isEqualTo: JobStatus.pending.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => JobModel.fromFirestore(doc)).toList();
    });
  }

  Stream<JobModel?> getJobById(String jobId) {
    return _firestore.collection('jobs').doc(jobId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return JobModel.fromFirestore(doc);
    });
  }

  Future<String> createJob(JobModel job) async {
    final docRef = await _firestore.collection('jobs').add(job.toFirestore());
    return docRef.id;
  }

  Future<void> updateJob(JobModel job) async {
    await _firestore.collection('jobs').doc(job.id).update(job.toFirestore());
  }

  Future<void> acceptJob(String jobId, String cleanerId, String cleanerName, String? cleanerEmail, String? cleanerPhone) async {
    await _firestore.collection('jobs').doc(jobId).update({
      'cleanerId': cleanerId,
      'cleanerName': cleanerName,
      'cleanerEmail': cleanerEmail,
      'cleanerPhone': cleanerPhone,
      'status': 'pending_approval', // Wait for client approval
      'acceptedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> completeJob(String jobId) async {
    await _firestore.collection('jobs').doc(jobId).update({
      'status': JobStatus.completed.name,
      'completedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> cancelJob(String jobId) async {
    await _firestore.collection('jobs').doc(jobId).update({
      'status': JobStatus.cancelled.name,
      'cancelledAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
