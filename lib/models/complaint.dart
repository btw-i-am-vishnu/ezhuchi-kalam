import 'package:latlong2/latlong.dart';

const complaintStatuses = ['Submitted', 'Assigned', 'In Progress', 'Resolved'];

class Complaint {
  Complaint({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.reporterRef,
    required this.upvotes,
    required this.createdAt,
    this.hasBeforeImage = false,
    this.hasAfterImage = false,
    this.remarks = '',
    this.photoReviewStatus = 'Not provided',
    this.photoReviewNote = '',
    this.photoReviewedAt,
    this.statusTimestamps = const {},
  });

  final String id, title, description, category, priority, status, reporterRef;
  final double latitude, longitude;
  final int upvotes;
  final DateTime createdAt;
  final bool hasBeforeImage, hasAfterImage;
  final String remarks;
  final String photoReviewStatus, photoReviewNote;
  final DateTime? photoReviewedAt;
  final Map<String, DateTime> statusTimestamps;
  LatLng get point => LatLng(latitude, longitude);

  factory Complaint.fromMap(String id, Map<String, dynamic> data) {
    final timestampMap = data['statusTimestamps'] as Map? ?? const {};
    final votes = data['votes'] as Map? ?? const {};
    // Old complaints keep their accumulated count as a base. New votes are
    // recorded once per anonymous voter token under `votes`.
    final upvoteBase = (data['upvoteBase'] as num?)?.toInt() ??
        (data['upvotes'] as num?)?.toInt() ??
        0;
    return Complaint(
      id: id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? 'Other',
      priority: data['priority'] as String? ?? 'Low',
      status: data['status'] as String? ?? 'Submitted',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      reporterRef: data['reporterRef'] as String? ?? '',
      upvotes: upvoteBase + votes.length,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (data['createdAt'] as num?)?.toInt() ?? 0,
      ),
      hasBeforeImage: data['hasBeforeImage'] as bool? ?? false,
      hasAfterImage: data['hasAfterImage'] as bool? ?? false,
      remarks: data['remarks'] as String? ?? '',
      photoReviewStatus: data['photoReviewStatus'] as String? ??
          ((data['hasBeforeImage'] as bool? ?? false)
              ? 'Pending review'
              : 'Not provided'),
      photoReviewNote: data['photoReviewNote'] as String? ?? '',
      photoReviewedAt: data['photoReviewedAt'] is num
          ? DateTime.fromMillisecondsSinceEpoch(
              (data['photoReviewedAt'] as num).toInt())
          : null,
      statusTimestamps: timestampMap.map((key, value) => MapEntry(
            key.toString(),
            DateTime.fromMillisecondsSinceEpoch((value as num).toInt()),
          )),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
        'status': status,
        'latitude': latitude,
        'longitude': longitude,
        'reporterRef': reporterRef,
        'upvotes': upvotes,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'hasBeforeImage': hasBeforeImage,
        'hasAfterImage': hasAfterImage,
        'remarks': remarks,
        'photoReviewStatus': photoReviewStatus,
        'photoReviewNote': photoReviewNote,
        if (photoReviewedAt != null)
          'photoReviewedAt': photoReviewedAt!.millisecondsSinceEpoch,
        'statusTimestamps': statusTimestamps.map(
          (key, value) => MapEntry(key, value.millisecondsSinceEpoch),
        ),
      };
}
