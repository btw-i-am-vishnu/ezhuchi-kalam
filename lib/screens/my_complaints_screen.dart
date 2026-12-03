import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/complaint.dart';
import '../services/complaint_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/complaint_card.dart';

class MyComplaintsScreen extends StatelessWidget {
  const MyComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context) => AppShell(
        title: 'My reports',
        body: StreamBuilder<List<Complaint>>(
          stream: ComplaintService.instance.watchMine(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                  child:
                      Text('Could not load your reports: ${snapshot.error}'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.data!.isEmpty) {
              return const Center(
                  child: Text('You have not submitted any reports yet.'));
            }
            final reports = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final complaint = reports[index];
                final step =
                    complaintStatuses.indexOf(complaint.status).clamp(0, 3);
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ComplaintCard(
                          complaint: complaint,
                          showVote: false,
                          embedded: true,
                        ),
                        const Padding(
                          padding: EdgeInsets.fromLTRB(8, 8, 8, 4),
                          child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Progress')),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: _CompactStatusProgress(
                            complaint: complaint,
                            currentStep: step,
                          ),
                        ),
                        if (complaint.remarks.isNotEmpty)
                          Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                  'Officer remarks: ${complaint.remarks}')),
                        if (complaint.hasBeforeImage || complaint.hasAfterImage)
                          _EvidenceComparison(complaint: complaint),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      );
}

class _CompactStatusProgress extends StatelessWidget {
  const _CompactStatusProgress(
      {required this.complaint, required this.currentStep});
  final Complaint complaint;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    const keys = ['submittedAt', 'assignedAt', 'inProgressAt', 'resolvedAt'];
    final dates = keys
        .map((key) => complaint.statusTimestamps[key])
        .toList(growable: false);
    return Column(
      children: [
        SizedBox(
          height: 22,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                left: 14,
                right: 14,
                child: Container(height: 2, color: const Color(0xFFD8D9DC)),
              ),
              Row(
                children: List.generate(complaintStatuses.length, (index) {
                  final complete = index <= currentStep;
                  return Expanded(
                    child: Align(
                      alignment: Alignment.center,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        width: 21,
                        height: 21,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: complete ? Colors.black : Colors.white,
                          border: Border.all(
                            color: complete
                                ? Colors.black
                                : const Color(0xFFBFC1C5),
                            width: 2,
                          ),
                        ),
                        child: complete
                            ? const Icon(Icons.check,
                                size: 14, color: Colors.white)
                            : null,
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(complaintStatuses.length, (index) {
            final date = dates[index];
            return Expanded(
              child: Column(
                children: [
                  Text(
                    complaintStatuses[index],
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontSize: 9,
                          height: 1.15,
                          fontWeight: index <= currentStep
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    date == null
                        ? '—'
                        : DateFormat('d MMM').format(date.toLocal()),
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(fontSize: 9, color: const Color(0xFF66686B)),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _EvidenceComparison extends StatefulWidget {
  const _EvidenceComparison({required this.complaint});
  final Complaint complaint;

  @override
  State<_EvidenceComparison> createState() => _EvidenceComparisonState();
}

class _EvidenceComparisonState extends State<_EvidenceComparison> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) => ExpansionTile(
        title: const Text('Before and after evidence'),
        onExpansionChanged: (expanded) => setState(() => _expanded = expanded),
        children: _expanded
            ? [
                Row(
                  children: [
                    if (widget.complaint.hasBeforeImage)
                      Expanded(child: _photo('Before', 'before')),
                    if (widget.complaint.hasAfterImage)
                      Expanded(child: _photo('After', 'after')),
                  ],
                ),
              ]
            : const [],
      );

  Widget _photo(String label, String kind) => Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          children: [
            Text(label),
            FutureBuilder(
              future: ComplaintService.instance
                  .getEvidence(widget.complaint.id, kind),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const SizedBox(
                    height: 120,
                    child: Center(child: Icon(Icons.broken_image)),
                  );
                }
                if (!snapshot.hasData) {
                  return const SizedBox(
                    height: 120,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                return ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(snapshot.data!,
                      height: 120, fit: BoxFit.cover),
                );
              },
            ),
          ],
        ),
      );
}
