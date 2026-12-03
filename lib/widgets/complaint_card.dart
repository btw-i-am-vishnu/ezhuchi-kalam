import 'package:flutter/material.dart';
import '../models/complaint.dart';
import '../services/complaint_service.dart';
import '../theme/app_theme.dart';
import '../l10n/app_strings.dart';

class ComplaintCard extends StatelessWidget {
  const ComplaintCard(
      {super.key,
      required this.complaint,
      this.showVote = true,
      this.embedded = false,
      this.onTap});
  final Complaint complaint;
  final bool showVote;
  final bool embedded;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final content = InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(complaint.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold))),
                _tag(
                    complaint.priority,
                    complaint.priority == 'High'
                        ? Theme.of(context).colorScheme.error
                        : complaint.priority == 'Medium'
                            ? Theme.of(context).colorScheme.secondary
                            : const Color(0xFF777775))
              ]),
              const SizedBox(height: 8),
              Text(complaint.description,
                  maxLines: 3, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 6, children: [
                _tag(complaint.category, const Color(0xFF777775)),
                _tag(
                    complaint.status,
                    complaint.status == 'Resolved'
                        ? Theme.of(context).colorScheme.error
                        : Theme.of(context).colorScheme.secondary),
                if (complaint.photoReviewStatus == 'Suspicious')
                  _tag(AppStrings.of(context).text('Photo suspicious'),
                      AppTheme.signalRed),
                if (complaint.photoReviewStatus == 'Verified')
                  _tag(AppStrings.of(context).text('Photo verified'),
                      const Color(0xFF66686B)),
                Text('Ticket ${complaint.id.substring(0, 8)}',
                    style: Theme.of(context).textTheme.labelMedium)
              ]),
              const SizedBox(height: 10),
              LayoutBuilder(builder: (context, constraints) {
                final location = Row(children: [
                  Icon(Icons.location_on_outlined,
                      size: 16, color: Theme.of(context).colorScheme.error),
                  const SizedBox(width: 4),
                  Expanded(
                      child: Text(
                          '${complaint.latitude.toStringAsFixed(4)}, ${complaint.longitude.toStringAsFixed(4)}')),
                ]);
                final vote = Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('${complaint.upvotes} upvotes'),
                  if (showVote) _voteButton(context),
                ]);
                if (constraints.maxWidth < 340) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      location,
                      Align(alignment: Alignment.centerRight, child: vote)
                    ],
                  );
                }
                return Row(children: [
                  Expanded(child: location),
                  vote,
                ]);
              })
            ])));
    final card = embedded
        ? content
        : Card(
            clipBehavior: Clip.antiAlias,
            elevation: 1.5,
            shadowColor: const Color(0x1A29345C),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: complaint.priority == 'High'
                    ? AppTheme.signalRed.withValues(alpha: .6)
                    : AppTheme.line,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: complaint.priority == 'High'
                          ? [AppTheme.signalRed, AppTheme.violet]
                          : [AppTheme.teal, AppTheme.violet],
                    ),
                  ),
                ),
                content,
              ],
            ),
          );
    return TweenAnimationBuilder<double>(
      key: ValueKey(complaint.id),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      child: card,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 12),
          child: child,
        ),
      ),
    );
  }

  Widget _tag(String text, Color c) => Chip(
      label: Text(text.toUpperCase(),
          style: const TextStyle(
              color: AppTheme.ink, fontWeight: FontWeight.w700)),
      visualDensity: VisualDensity.compact,
      backgroundColor: c.withValues(alpha: .08),
      side: BorderSide(color: c.withValues(alpha: .18)));

  Widget _voteButton(BuildContext context) => IconButton(
        tooltip: 'Upvote',
        style: IconButton.styleFrom(
            foregroundColor: AppTheme.signalRed,
            backgroundColor: AppTheme.signalRed.withValues(alpha: .08)),
        onPressed: () async {
          try {
            final added = await ComplaintService.instance.upvote(
              complaint.id,
              complaintReporterRef: complaint.reporterRef,
              status: complaint.status,
            );
            if (!context.mounted) return;
            if (added == UpvoteResult.added) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Upvote added.')),
              );
            } else if (added == UpvoteResult.alreadyVoted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('You already voted on this report.')),
              );
            }
          } catch (e) {
            debugPrint('Upvote failed: $e');
          }
        },
        icon: const Icon(Icons.arrow_upward),
      );
}
