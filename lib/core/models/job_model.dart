import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

enum JobType {
  home,
  office,
  deepClean,
  moveInOut,
  postConstruction,
  other,
}

enum JobStatus {
  pending,
  matched,
  accepted,
  pendingApproval, // Cleaner accepted, waiting for client approval
  approved, // Client approved the cleaner
  inProgress,
  completed,
  cancelled,
  disputed,
}

enum JobPriority {
  instant,
  scheduled,
}

class JobModel {
  final String id;
  final String clientId;
  final String clientName;
  final String? clientEmail;
  final String? clientPhone;
  final String? cleanerId;
  final String? cleanerName;
  final String? cleanerEmail;
  final String? cleanerPhone;
  final JobType jobType;
  final JobStatus status;
  final JobPriority priority;

  // Location details
  final String address;
  final String? postcode;
  final String? addressLine1;
  final String? addressLine2;
  final GeoLocation location;

  // Scheduling
  final DateTime requestedDate;
  final String requestedTime; // e.g., "09:00 AM - 12:00 PM"
  final int estimatedDurationMinutes;

  // Pricing
  final double suggestedPrice;
  final bool showPriceToCleaners; // Client can hide price from cleaners
  final double? agreedPrice;
  final double? platformFee;
  final double? cleanerEarnings;

  // Job details
  final String description;
  final List<String> requirements; // e.g., ["Pet-friendly", "Bring supplies"]
  final List<String> photos; // URLs to job photos

  // Timestamps
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? acceptedAt;
  final DateTime? approvedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;

  // Payment
  final String? stripePaymentIntentId;
  final bool isPaid;
  final bool? cleanerPaidPlatformFee;
  final double? cleanerPlatformFeeAmount;

  // Matching
  final List<String> notifiedCleaners; // IDs of cleaners who were notified

  JobModel({
    required this.id,
    required this.clientId,
    required this.clientName,
    this.clientEmail,
    this.clientPhone,
    this.cleanerId,
    this.cleanerName,
    this.cleanerEmail,
    this.cleanerPhone,
    required this.jobType,
    required this.status,
    required this.priority,
    required this.address,
    this.postcode,
    this.addressLine1,
    this.addressLine2,
    required this.location,
    required this.requestedDate,
    required this.requestedTime,
    required this.estimatedDurationMinutes,
    required this.suggestedPrice,
    this.showPriceToCleaners = true,
    this.agreedPrice,
    this.platformFee,
    this.cleanerEarnings,
    required this.description,
    this.requirements = const [],
    this.photos = const [],
    required this.createdAt,
    required this.updatedAt,
    this.acceptedAt,
    this.approvedAt,
    this.completedAt,
    this.cancelledAt,
    this.stripePaymentIntentId,
    this.isPaid = false,
    this.cleanerPaidPlatformFee,
    this.cleanerPlatformFeeAmount,
    this.notifiedCleaners = const [],
  });

  factory JobModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // Handle status conversion (web uses 'pending_approval', mobile uses 'pendingApproval')
    String statusStr = data['status'] ?? 'pending';
    statusStr = statusStr.replaceAll('_', ''); // Convert pending_approval to pendingapproval

    return JobModel(
      id: doc.id,
      clientId: data['clientId'] ?? '',
      clientName: data['clientName'] ?? '',
      clientEmail: data['clientEmail'],
      clientPhone: data['clientPhone'],
      cleanerId: data['cleanerId'],
      cleanerName: data['cleanerName'],
      cleanerEmail: data['cleanerEmail'],
      cleanerPhone: data['cleanerPhone'],
      jobType: JobType.values.firstWhere(
        (e) => e.name == data['jobType'],
        orElse: () => JobType.home,
      ),
      status: JobStatus.values.firstWhere(
        (e) => e.name.toLowerCase() == statusStr.toLowerCase(),
        orElse: () => JobStatus.pending,
      ),
      priority: JobPriority.values.firstWhere(
        (e) => e.name == data['priority'],
        orElse: () => JobPriority.scheduled,
      ),
      address: data['address'] ?? '',
      postcode: data['postcode'],
      addressLine1: data['addressLine1'],
      addressLine2: data['addressLine2'],
      location: GeoLocation.fromMap(data['location']),
      requestedDate: (data['requestedDate'] as Timestamp).toDate(),
      requestedTime: data['requestedTime'] ?? '',
      estimatedDurationMinutes: data['estimatedDurationMinutes'] ?? 60,
      suggestedPrice: (data['suggestedPrice'] ?? 0.0).toDouble(),
      showPriceToCleaners: data['showPriceToCleaners'] ?? true,
      agreedPrice: data['agreedPrice']?.toDouble(),
      platformFee: data['platformFee']?.toDouble(),
      cleanerEarnings: data['cleanerEarnings']?.toDouble(),
      description: data['description'] ?? '',
      requirements: List<String>.from(data['requirements'] ?? []),
      photos: List<String>.from(data['photos'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      acceptedAt: data['acceptedAt'] != null
          ? (data['acceptedAt'] as Timestamp).toDate()
          : null,
      approvedAt: data['approvedAt'] != null
          ? (data['approvedAt'] as Timestamp).toDate()
          : null,
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      cancelledAt: data['cancelledAt'] != null
          ? (data['cancelledAt'] as Timestamp).toDate()
          : null,
      stripePaymentIntentId: data['stripePaymentIntentId'],
      isPaid: data['isPaid'] ?? false,
      cleanerPaidPlatformFee: data['cleanerPaidPlatformFee'],
      cleanerPlatformFeeAmount: data['cleanerPlatformFeeAmount']?.toDouble(),
      notifiedCleaners: List<String>.from(data['notifiedCleaners'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    // Convert status to match web format (pendingApproval -> pending_approval)
    String statusStr = status.name;
    if (status == JobStatus.pendingApproval) {
      statusStr = 'pending_approval';
    } else if (status == JobStatus.inProgress) {
      statusStr = 'in_progress';
    }

    return {
      'clientId': clientId,
      'clientName': clientName,
      'clientEmail': clientEmail,
      'clientPhone': clientPhone,
      'cleanerId': cleanerId,
      'cleanerName': cleanerName,
      'cleanerEmail': cleanerEmail,
      'cleanerPhone': cleanerPhone,
      'jobType': jobType.name,
      'status': statusStr,
      'priority': priority.name,
      'address': address,
      'postcode': postcode,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'location': location.toMap(),
      'requestedDate': Timestamp.fromDate(requestedDate),
      'requestedTime': requestedTime,
      'estimatedDurationMinutes': estimatedDurationMinutes,
      'suggestedPrice': suggestedPrice,
      'showPriceToCleaners': showPriceToCleaners,
      'agreedPrice': agreedPrice,
      'platformFee': platformFee,
      'cleanerEarnings': cleanerEarnings,
      'description': description,
      'requirements': requirements,
      'photos': photos,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'acceptedAt': acceptedAt != null ? Timestamp.fromDate(acceptedAt!) : null,
      'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
      'completedAt':
          completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'cancelledAt':
          cancelledAt != null ? Timestamp.fromDate(cancelledAt!) : null,
      'stripePaymentIntentId': stripePaymentIntentId,
      'isPaid': isPaid,
      'cleanerPaidPlatformFee': cleanerPaidPlatformFee,
      'cleanerPlatformFeeAmount': cleanerPlatformFeeAmount,
      'notifiedCleaners': notifiedCleaners,
    };
  }

  JobModel copyWith({
    String? cleanerId,
    String? cleanerName,
    String? cleanerEmail,
    String? cleanerPhone,
    JobStatus? status,
    double? agreedPrice,
    double? platformFee,
    double? cleanerEarnings,
    DateTime? updatedAt,
    DateTime? acceptedAt,
    DateTime? approvedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    String? stripePaymentIntentId,
    bool? isPaid,
    bool? cleanerPaidPlatformFee,
    double? cleanerPlatformFeeAmount,
    List<String>? notifiedCleaners,
  }) {
    return JobModel(
      id: id,
      clientId: clientId,
      clientName: clientName,
      clientEmail: clientEmail,
      clientPhone: clientPhone,
      cleanerId: cleanerId ?? this.cleanerId,
      cleanerName: cleanerName ?? this.cleanerName,
      cleanerEmail: cleanerEmail ?? this.cleanerEmail,
      cleanerPhone: cleanerPhone ?? this.cleanerPhone,
      jobType: jobType,
      status: status ?? this.status,
      priority: priority,
      address: address,
      postcode: postcode,
      addressLine1: addressLine1,
      addressLine2: addressLine2,
      location: location,
      requestedDate: requestedDate,
      requestedTime: requestedTime,
      estimatedDurationMinutes: estimatedDurationMinutes,
      suggestedPrice: suggestedPrice,
      showPriceToCleaners: showPriceToCleaners,
      agreedPrice: agreedPrice ?? this.agreedPrice,
      platformFee: platformFee ?? this.platformFee,
      cleanerEarnings: cleanerEarnings ?? this.cleanerEarnings,
      description: description,
      requirements: requirements,
      photos: photos,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      stripePaymentIntentId:
          stripePaymentIntentId ?? this.stripePaymentIntentId,
      isPaid: isPaid ?? this.isPaid,
      cleanerPaidPlatformFee: cleanerPaidPlatformFee ?? this.cleanerPaidPlatformFee,
      cleanerPlatformFeeAmount: cleanerPlatformFeeAmount ?? this.cleanerPlatformFeeAmount,
      notifiedCleaners: notifiedCleaners ?? this.notifiedCleaners,
    );
  }
}
