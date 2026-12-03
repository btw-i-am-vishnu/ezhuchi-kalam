import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/complaint.dart';
import '../services/ai_classifier.dart';
import '../services/camera_service.dart';
import '../services/complaint_service.dart';
import '../theme/app_theme.dart';
import '../services/location_service.dart';
import '../services/photo_risk_screening.dart';
import '../widgets/app_shell.dart';
import '../widgets/complaint_map.dart';

class SubmitComplaintScreen extends StatefulWidget {
  const SubmitComplaintScreen({super.key});
  @override
  State<SubmitComplaintScreen> createState() => _SubmitComplaintScreenState();
}

class _SubmitComplaintScreenState extends State<SubmitComplaintScreen> {
  final _title = TextEditingController(),
      _description = TextEditingController();
  LatLng _point = LocationService.fallback;
  Uint8List? _photo;
  bool _locating = true, _saving = false;
  ComplaintClassification _classification = AiClassifier.classify('');
  @override
  void initState() {
    super.initState();
    LocationService.current().then((p) {
      if (mounted) {
        setState(() {
          _point = p;
          _locating = false;
        });
      }
    });
    _description.addListener(() => setState(() => _classification =
        AiClassifier.classify('${_title.text} ${_description.text}')));
    _title.addListener(() => setState(() => _classification =
        AiClassifier.classify('${_title.text} ${_description.text}')));
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _camera() async {
    final photo = await Navigator.push<Uint8List>(
        context,
        MaterialPageRoute(
            builder: (_) =>
                WatermarkedCameraScreen(location: _point, purpose: 'Before')));
    if (photo != null) setState(() => _photo = photo);
  }

  Future<void> _submit() async {
    if (_title.text.trim().isEmpty || _description.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Add a title and description.')));
      return;
    }
    setState(() => _saving = true);
    try {
      final matches = await ComplaintService.instance
          .nearby(_classification.category, _point);
      if (!mounted) return;
      if (matches.isNotEmpty) {
        final selected = await showDialog<Complaint>(
            context: context,
            builder: (ctx) => AlertDialog(
                    insetPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 24),
                    title: const Text('A nearby report already exists'),
                    content: SizedBox(
                        width: double.maxFinite,
                        height: MediaQuery.sizeOf(context).height * .48,
                        child: ListView(
                            shrinkWrap: true,
                            children: matches
                                .map((c) => ListTile(
                                    title: Text(c.title),
                                    subtitle: Text(
                                        '${c.category} · ${c.upvotes} upvotes'),
                                    trailing: const Icon(Icons.arrow_upward),
                                    onTap: () => Navigator.pop(ctx, c)))
                                .toList())),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Create new ticket anyway'))
                    ]));
        if (selected != null) {
          final result = await ComplaintService.instance.upvote(
            selected.id,
            complaintReporterRef: selected.reporterRef,
            status: selected.status,
          );
          if (mounted) {
            final message = switch (result) {
              UpvoteResult.added => 'Nearby report upvoted.',
              UpvoteResult.alreadyVoted => 'You already voted on this report.',
              UpvoteResult.ownReport => 'You cannot upvote your own report.',
              UpvoteResult.resolved => 'This report is already resolved.',
            };
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
            Navigator.pop(context);
          }
          return;
        }
      }
      final photoReview = PhotoRiskScreening.assess(_photo);
      await ComplaintService.instance.submit(
          title: _title.text,
          description: _description.text,
          category: _classification.category,
          priority: _classification.priority,
          point: _point,
          image: _photo,
          photoReviewStatus: photoReview.status,
          photoReviewNote: photoReview.note);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Your report has been submitted.')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not submit report: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppShell(
      title: 'Raise a report',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
            controller: _title,
            decoration: const InputDecoration(
                labelText: 'Short title', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(
            controller: _description,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
                labelText: 'Describe the issue', border: OutlineInputBorder())),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: .96, end: 1).animate(animation),
              child: child,
            ),
          ),
          child: Wrap(
            key: ValueKey(
                '${_classification.category}-${_classification.priority}'),
            spacing: 8,
            children: [
              Chip(
                  label: Text('AI category: ${_classification.category}',
                      style: const TextStyle(color: AppTheme.ink))),
              Chip(
                  label: Text('Priority: ${_classification.priority}',
                      style: const TextStyle(color: AppTheme.ink))),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
            height: 240,
            child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ComplaintMap(
                    complaints: const [],
                    picker: true,
                    selected: _point,
                    onSelected: (p) => setState(() => _point = p)))),
        ListTile(
            leading: const Icon(Icons.my_location),
            title:
                Text(_locating ? 'Getting GPS location…' : 'Pinned location'),
            subtitle: Text(
                '${_point.latitude.toStringAsFixed(6)}, ${_point.longitude.toStringAsFixed(6)}'),
            trailing: IconButton(
                tooltip: 'Use current location',
                onPressed: () async {
                  setState(() => _locating = true);
                  final p = await LocationService.current();
                  if (mounted) {
                    setState(() {
                      _point = p;
                      _locating = false;
                    });
                  }
                },
                icon: const Icon(Icons.refresh))),
        OutlinedButton.icon(
            onPressed: _camera,
            icon: const Icon(Icons.camera_alt),
            label: Text(_photo == null
                ? 'Capture watermarked live photo'
                : 'Retake photo')),
        if (_photo != null)
          Padding(
              padding: const EdgeInsets.all(8),
              child: Image.memory(_photo!, height: 160, fit: BoxFit.cover)),
        const SizedBox(height: 12),
        FilledButton.icon(
            onPressed: _saving ? null : _submit,
            icon: const Icon(Icons.send),
            label: Text(_saving ? 'Submitting…' : 'Check nearby and submit'))
      ]));
}
