import 'package:flutter/material.dart';
import '../models/complaint.dart';
import '../services/complaint_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/complaint_card.dart';
import '../widgets/complaint_map.dart';
import '../theme/app_theme.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});
  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  String _category = 'All';
  bool _map = false;

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Community feed',
      actions: [
        IconButton(
          tooltip: _map ? 'List view' : 'Map view',
          onPressed: () => setState(() => _map = !_map),
          icon: Icon(_map ? Icons.list : Icons.map_outlined),
        ),
      ],
      body: StreamBuilder<List<Complaint>>(
        stream: ComplaintService.instance.watchAll(),
        builder: (context, snapshot) {
          final all = snapshot.data ?? [];
          final reports = _category == 'All'
              ? all
              : all.where((c) => c.category == _category).toList();
          if (snapshot.hasError) {
            return Center(
                child: Text('Could not load complaints: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              SizedBox(
                height: 56,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    'All',
                    'Road',
                    'Water',
                    'Electricity',
                    'Garbage',
                    'Other'
                  ]
                      .map((item) => Padding(
                            padding: const EdgeInsets.all(4),
                            child: ChoiceChip(
                              label: Text(item,
                                  style: const TextStyle(color: AppTheme.ink)),
                              selected: _category == item,
                              onSelected: (_) =>
                                  setState(() => _category = item),
                            ),
                          ))
                      .toList(),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, .025),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: _map
                      ? ComplaintMap(
                          key: ValueKey('map-$_category'),
                          complaints: reports,
                        )
                      : reports.isEmpty
                          ? Center(
                              key: const ValueKey('empty'),
                              child: const Text(
                                  'No reports yet. Be the first to report an issue.'))
                          : ListView.builder(
                              key: ValueKey('list-$_category'),
                              padding: const EdgeInsets.all(12),
                              itemCount: reports.length,
                              itemBuilder: (_, i) =>
                                  ComplaintCard(complaint: reports[i]),
                            ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
