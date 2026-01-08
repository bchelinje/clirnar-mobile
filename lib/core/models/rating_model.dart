import 'package:cloud_firestore/cloud_firestore.dart';

class RatingModel {
  final String id;
  final String jobId;
  final String clientId;
  final String clientName;
  final String cleanerId;
  final String cleanerName;
  final double rating; // 1-5
  final String? review;
  final List<String> tags; // e.g., ["punctual", "thorough", "friendly"]
  final DateTime createdAt;

  RatingModel({
    required this.id,
    required this.jobId,
    required this.clientId,
    required this.clientName,
    required this.cleanerId,
    required this.cleanerName,
    required this.rating,
    this.review,
    this.tags = const [],
    required this.createdAt,
  });

  factory RatingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RatingModel(
      id: doc.id,
      jobId: data['jobId'] ?? '',
      clientId: data['clientId'] ?? '',
      clientName: data['clientName'] ?? '',
      cleanerId: data['cleanerId'] ?? '',
      cleanerName: data['cleanerName'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      review: data['review'],
      tags: List<String>.from(data['tags'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'jobId': jobId,
      'clientId': clientId,
      'clientName': clientName,
      'cleanerId': cleanerId,
      'cleanerName': cleanerName,
      'rating': rating,
      'review': review,
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
