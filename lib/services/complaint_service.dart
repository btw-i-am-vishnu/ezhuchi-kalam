import 'dart:convert';
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:image/image.dart' as img;
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';
import '../models/complaint.dart';

enum UpvoteResult { added, alreadyVoted, ownReport, resolved }

class ComplaintService {
  ComplaintService._();
  static final instance = ComplaintService._();
  final _db = FirebaseDatabase.instance.ref();
  static const maxEvidenceBytes = 256 * 1024;
  final Map<String, Future<Uint8List?>> _evidenceCache = {};

  DatabaseReference get _items => _db.child('complaints');

  Stream<List<Complaint>> watchAll() => _items
      .orderByChild('createdAt')
      .onValue
      .map((event) => _decode(event.snapshot));

  Stream<List<Complaint>> watchMine() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _mineStream(uid);
  }

  Stream<List<Complaint>> _mineStream(String uid) async* {
    final token = await _reporterRef(uid);
    yield* _items
        .orderByChild('reporterRef')
        .equalTo(token)
        .onValue
        .map((event) => _decode(event.snapshot));
  }

  List<Complaint> _decode(DataSnapshot snapshot) {
    final value = snapshot.value;
    if (value is! Map) return const [];
    final complaints = <Complaint>[];
    for (final entry in value.entries) {
      if (entry.value is Map) {
        complaints.add(Complaint.fromMap(
          entry.key.toString(),
          Map<String, dynamic>.from(entry.value as Map),
        ));
      }
    }
    complaints.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return complaints;
  }

  Future<String> _reporterRef(String uid) async {
    final value = (await _db.child('users/$uid/reporterRef').get()).value;
    if (value is! String || value.isEmpty) {
      throw StateError(
          'Your private account profile is not initialized. Sign out and back in.');
    }
    return value;
  }

  Future<Uint8List> _compressEvidence(Uint8List bytes) async {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw StateError('The captured photo could not be decoded.');
    }
    final resized =
        decoded.width > 720 ? img.copyResize(decoded, width: 720) : decoded;
    var compressed = Uint8List.fromList(img.encodeJpg(resized, quality: 62));
    if (compressed.length > maxEvidenceBytes) {
      final smaller = img.copyResize(resized, width: 480);
      compressed = Uint8List.fromList(img.encodeJpg(smaller, quality: 48));
    }
    if (compressed.length > maxEvidenceBytes) {
      throw StateError(
          'Photo is too large for the free database quota. Retake it closer to the issue.');
    }
    return compressed;
  }

  Future<Uint8List?> getEvidence(String id, String kind) =>
      _evidenceCache.putIfAbsent('$id/$kind', () async {
        final value =
            (await _db.child('complaintEvidence/$id/$kind').get()).value;
        if (value is! String) return null;
        return Uint8List.fromList(base64Decode(value));
      });

  Future<List<Complaint>> nearby(String category, LatLng at,
      {double radiusMeters = 50}) async {
    final snapshot = await _items.get();
    const distance = Distance();
    return _decode(snapshot)
        .where((c) => c.category == category && c.status != 'Resolved')
        .where(
            (c) => distance.as(LengthUnit.Meter, at, c.point) <= radiusMeters)
        .toList();
  }

  Future<void> submit({
    required String title,
    required String description,
    required String category,
    required String priority,
    required LatLng point,
    required Uint8List? image,
    required String photoReviewStatus,
    required String photoReviewNote,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final reporterRef = await _reporterRef(uid);
    final id = const Uuid().v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    final imageData = image == null ? null : await _compressEvidence(image);
    await _items.child(id).set({
      'title': title.trim(),
      'description': description.trim(),
      'category': category,
      'priority': priority,
      'status': 'Submitted',
      'latitude': point.latitude,
      'longitude': point.longitude,
      'reporterRef': reporterRef,
      'upvotes': 1,
      'upvoteBase': 1,
      'createdAt': now,
      'statusTimestamps': {'submittedAt': now},
      'hasBeforeImage': imageData != null,
      'hasAfterImage': false,
      'photoReviewStatus': photoReviewStatus,
      'photoReviewNote': photoReviewNote,
      'remarks': '',
    });
    if (imageData != null) {
      await _db
          .child('complaintEvidence/$id/before')
          .set(base64Encode(imageData));
      _evidenceCache['$id/before'] = Future.value(imageData);
    }
  }

  Future<UpvoteResult> upvote(
    String id, {
    required String complaintReporterRef,
    required String status,
  }) async {
    if (status == 'Resolved') return UpvoteResult.resolved;
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final voterToken = await _reporterRef(uid);
    if (complaintReporterRef == voterToken) return UpvoteResult.ownReport;
    final ref = _items.child('$id/votes/$voterToken');
    final result = await ref.runTransaction((current) {
      if (current == true) return Transaction.abort();
      return Transaction.success(true);
    });
    return result.committed ? UpvoteResult.added : UpvoteResult.alreadyVoted;
  }

  Future<void> updateStatus(Complaint complaint, String status, String remarks,
      Uint8List? after) async {
    if (complaint.status == 'Resolved') {
      throw StateError('Resolved complaints are locked.');
    }
    final afterData = status == 'Resolved' && after != null
        ? await _compressEvidence(after)
        : null;
    if (status == 'Resolved' && afterData == null && !complaint.hasAfterImage) {
      throw StateError('Capture a live after photo before resolving.');
    }
    if (afterData != null) {
      await _db
          .child('complaintEvidence/${complaint.id}/after')
          .set(base64Encode(afterData));
      _evidenceCache['${complaint.id}/after'] = Future.value(afterData);
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    await _items.child(complaint.id).update({
      'status': status,
      'remarks': remarks.trim(),
      'hasAfterImage': afterData != null || complaint.hasAfterImage,
      'statusTimestamps/${_timestampKey(status)}': now,
      'updatedAt': now,
    });
  }

  Future<void> updatePhotoReview(
      Complaint complaint, String reviewStatus) async {
    if (!['Verified', 'Suspicious'].contains(reviewStatus)) {
      throw ArgumentError.value(reviewStatus, 'reviewStatus');
    }
    final ref = _items.child(complaint.id);
    await ref.child('photoReviewStatus').set(reviewStatus);
    await ref
        .child('photoReviewedAt')
        .set(DateTime.now().millisecondsSinceEpoch);
  }

  String _timestampKey(String status) => switch (status) {
        'Submitted' => 'submittedAt',
        'Assigned' => 'assignedAt',
        'In Progress' => 'inProgressAt',
        'Resolved' => 'resolvedAt',
        _ => 'updatedAt',
      };
}
