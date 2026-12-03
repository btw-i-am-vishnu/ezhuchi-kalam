import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/complaint.dart';
import '../services/auth_service.dart';
import '../services/camera_service.dart';
import '../services/complaint_service.dart';
import '../widgets/complaint_card.dart';
import '../widgets/complaint_map.dart';
import '../widgets/brand_title.dart';
import '../theme/app_theme.dart';
import '../l10n/app_strings.dart';

enum _AdminMenuAction { settings, signOut }

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key, this.categoryFilter});
  final String? categoryFilter;
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  String _filter = 'All';
  bool _map = false;

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
        future: AuthService.instance.currentRole(),
        builder: (context, role) {
          if (!role.hasData) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          if (role.data != 'admin') {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/feed', (_) => false);
              }
            });
            return const Scaffold(
                body: Center(child: Text('Admin access required.')));
          }
          return Scaffold(
            appBar: AppBar(
              title: BrandTitle(
                  title: AppStrings.of(context).text('Admin command center')),
              actions: [
                IconButton(
                    tooltip: 'Toggle map/list',
                    onPressed: () => setState(() => _map = !_map),
                    icon: Icon(_map ? Icons.list : Icons.map_outlined)),
                PopupMenuButton<_AdminMenuAction>(
                  tooltip: AppStrings.of(context).text('More options'),
                  onSelected: (action) async {
                    if (action == _AdminMenuAction.settings) {
                      Navigator.pushNamed(context, '/settings');
                    } else {
                      await AuthService.instance.signOut();
                      if (context.mounted) {
                        Navigator.pushNamedAndRemoveUntil(
                            context, '/', (_) => false);
                      }
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: _AdminMenuAction.settings,
                      child: Row(children: [
                        const Icon(Icons.settings_outlined),
                        const SizedBox(width: 12),
                        Text(AppStrings.of(context).text('Settings')),
                      ]),
                    ),
                    PopupMenuItem(
                      value: _AdminMenuAction.signOut,
                      child: Row(children: [
                        const Icon(Icons.logout),
                        const SizedBox(width: 12),
                        Text(AppStrings.of(context).text('Sign out')),
                      ]),
                    ),
                  ],
                ),
              ],
            ),
            body: StreamBuilder<List<Complaint>>(
              stream: ComplaintService.instance.watchAll(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                      child: Text('Could not load reports: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final all = snapshot.data!;
                final categoryReports = widget.categoryFilter == null
                    ? all
                    : all.where((c) => c.category == widget.categoryFilter);
                final active =
                    categoryReports.where((c) => c.status != 'Resolved').length;
                final high = categoryReports
                    .where(
                        (c) => c.priority == 'High' && c.status != 'Resolved')
                    .length;
                final progress = categoryReports
                    .where((c) => c.status == 'In Progress')
                    .length;
                final resolved =
                    categoryReports.where((c) => c.status == 'Resolved').length;
                final reports = categoryReports.where((c) {
                  if (_filter == 'Active') return c.status != 'Resolved';
                  if (_filter == 'High priority') {
                    return c.priority == 'High' && c.status != 'Resolved';
                  }
                  if (_filter == 'Photo review needed') {
                    return c.photoReviewStatus == 'Suspicious' ||
                        c.photoReviewStatus == 'Pending review';
                  }
                  return _filter == 'All' || c.status == _filter;
                }).toList();
                reports.sort((a, b) => _score(b).compareTo(_score(a)));
                return Column(
                  children: [
                    if (widget.categoryFilter != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                          child: ActionChip(
                            avatar: const Icon(Icons.arrow_back, size: 18),
                            label: Text('${widget.categoryFilter} · Change'),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                      child: GridView.count(
                        crossAxisCount: 2,
                        childAspectRatio: 2.1,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _summary('Active', '$active', Icons.report_problem,
                              'Active'),
                          _summary('High priority', '$high',
                              Icons.priority_high, 'High priority'),
                          _summary('In progress', '$progress',
                              Icons.engineering, 'In Progress'),
                          _summary('Resolved', '$resolved', Icons.check_circle,
                              'Resolved'),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 52,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children:
                            ['All', ...complaintStatuses, 'Photo review needed']
                                .map((item) => Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: ChoiceChip(
                                        label: Text(
                                            AppStrings.of(context).text(item),
                                            style: const TextStyle(
                                                color: AppTheme.ink)),
                                        selected: _filter == item,
                                        onSelected: (_) =>
                                            setState(() => _filter = item),
                                      ),
                                    ))
                                .toList(),
                      ),
                    ),
                    Expanded(
                      child: _map
                          ? ComplaintMap(complaints: reports)
                          : ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: reports.length,
                              itemBuilder: (_, i) => ComplaintCard(
                                complaint: reports[i],
                                showVote: false,
                                onTap: () => _details(reports[i]),
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      );

  int _score(Complaint c) =>
      (c.priority == 'High'
          ? 100000
          : c.priority == 'Medium'
              ? 10000
              : 0) +
      c.upvotes;

  Widget _summary(String label, String value, IconData icon, String filter) =>
      TweenAnimationBuilder<double>(
          tween: Tween(begin: .94, end: 1),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: Card(
            clipBehavior: Clip.antiAlias,
            color: _filter == filter ? const Color(0xFFE8E9EB) : null,
            child: InkWell(
              onTap: () =>
                  setState(() => _filter = _filter == filter ? 'All' : filter),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: filter == 'High priority'
                          ? const Color(0xFFDCDDDF)
                          : AppTheme.mint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: filter == 'High priority'
                          ? AppTheme.signalRed
                          : AppTheme.teal,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(value,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                    fontWeight: FontWeight.bold, height: 1)),
                        const SizedBox(height: 4),
                        Text(AppStrings.of(context).text(label).toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ));

  Future<void> _details(Complaint complaint) async {
    final remarks = TextEditingController(text: complaint.remarks);
    var status = complaint.status;
    Uint8List? after;
    final isLocked = complaint.status == 'Resolved';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheet) => Padding(
          padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(complaint.title,
                    style: Theme.of(sheetContext).textTheme.titleLarge),
                Text(
                    'Ticket ${complaint.id} · ${complaint.category} · ${complaint.priority} · ${complaint.upvotes} upvotes'),
                Text('Submitted ${complaint.createdAt.toLocal()}'),
                const SizedBox(height: 8),
                Text(complaint.description),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.verified_user_outlined),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                                AppStrings.of(sheetContext)
                                    .photoReview(complaint.photoReviewStatus),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                          ),
                        ]),
                        if (complaint.photoReviewNote.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(AppStrings.of(sheetContext)
                                .text(complaint.photoReviewNote)),
                          ),
                        if (complaint.hasBeforeImage) ...[
                          const SizedBox(height: 8),
                          Wrap(spacing: 8, children: [
                            OutlinedButton.icon(
                              onPressed: () async {
                                await ComplaintService.instance
                                    .updatePhotoReview(complaint, 'Verified');
                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                              },
                              icon: const Icon(Icons.verified_outlined),
                              label: Text(AppStrings.of(sheetContext)
                                  .text('Mark verified')),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                await ComplaintService.instance
                                    .updatePhotoReview(complaint, 'Suspicious');
                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                              },
                              icon: const Icon(Icons.flag_outlined),
                              label: Text(AppStrings.of(sheetContext)
                                  .text('Flag suspicious')),
                            ),
                          ]),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                    height: 180, child: ComplaintMap(complaints: [complaint])),
                if (complaint.hasBeforeImage) _evidence(complaint.id, 'before'),
                if (complaint.hasAfterImage) _evidence(complaint.id, 'after'),
                if (isLocked)
                  const ListTile(
                    leading: Icon(Icons.lock_outline),
                    title: Text('This complaint is resolved and locked.'),
                    contentPadding: EdgeInsets.zero,
                  )
                else
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: complaintStatuses
                        .map((value) =>
                            DropdownMenuItem(value: value, child: Text(value)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setSheet(() => status = value);
                    },
                  ),
                if (!isLocked)
                  TextField(
                      controller: remarks,
                      decoration:
                          const InputDecoration(labelText: 'Officer remarks'),
                      minLines: 2,
                      maxLines: 4),
                if (!isLocked && status == 'Resolved')
                  OutlinedButton.icon(
                    onPressed: () async {
                      final photo = await Navigator.push<Uint8List>(
                          sheetContext,
                          MaterialPageRoute(
                              builder: (_) => WatermarkedCameraScreen(
                                  location: complaint.point,
                                  purpose: 'After resolution')));
                      if (photo != null) setSheet(() => after = photo);
                    },
                    icon: const Icon(Icons.camera_alt),
                    label: Text(after == null
                        ? 'Capture live after photo'
                        : 'After photo captured'),
                  ),
                if (!isLocked)
                  FilledButton(
                    onPressed: () async {
                      if (status == 'Resolved' &&
                          after == null &&
                          !complaint.hasAfterImage) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text(
                                'Capture a live after photo before resolving.')));
                        return;
                      }
                      try {
                        await ComplaintService.instance.updateStatus(
                            complaint, status, remarks.text, after);
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      } catch (_) {
                        if (sheetContext.mounted) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Could not update. This complaint may already be resolved and locked.')));
                        }
                      }
                    },
                    child: const Text('Save update'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    remarks.dispose();
  }

  Widget _evidence(String complaintId, String kind) =>
      FutureBuilder<Uint8List?>(
        future: ComplaintService.instance.getEvidence(complaintId, kind),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data == null
              ? const SizedBox.shrink()
              : Image.memory(snapshot.data!, height: 150, fit: BoxFit.cover);
        },
      );
}
