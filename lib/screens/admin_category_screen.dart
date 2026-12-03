import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/complaint.dart';
import '../services/auth_service.dart';
import '../services/complaint_service.dart';
import '../theme/app_theme.dart';
import 'admin_dashboard_screen.dart';

enum _CategoryMenuAction { settings, signOut }

class AdminCategoryScreen extends StatelessWidget {
  const AdminCategoryScreen({super.key});

  static const _cardGradients = [
    [Color(0xFFF8F8F9), Color(0xFFE8E9EB)],
    [Color(0xFFF4F4F5), Color(0xFFE4E5E7)],
    [Color(0xFFF9F9FA), Color(0xFFE7E8EA)],
    [Color(0xFFF1F2F3), Color(0xFFE3E4E6)],
    [Color(0xFFF8F8F8), Color(0xFFE9EAEC)],
    [Color(0xFFF2F2F3), Color(0xFFE1E2E4)],
  ];

  static const _categories = [
    ('Others · All categories', Icons.dashboard_outlined),
    ('Road', Icons.add_road),
    ('Water', Icons.water_drop_outlined),
    ('Electricity', Icons.bolt_outlined),
    ('Garbage', Icons.delete_outline),
    ('Other', Icons.more_horiz),
  ];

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
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                    context, '/feed', (_) => false);
              }
            });
            return const Scaffold(body: SizedBox.shrink());
          }
          final strings = AppStrings.of(context);
          return Scaffold(
            appBar: AppBar(
              title: Text(strings.text('Choose a category')),
              actions: [
                PopupMenuButton<_CategoryMenuAction>(
                  tooltip: strings.text('More options'),
                  onSelected: (action) async {
                    if (action == _CategoryMenuAction.settings) {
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
                      value: _CategoryMenuAction.settings,
                      child: Row(children: [
                        const Icon(Icons.settings_outlined),
                        const SizedBox(width: 12),
                        Text(strings.text('Settings')),
                      ]),
                    ),
                    PopupMenuItem(
                      value: _CategoryMenuAction.signOut,
                      child: Row(children: [
                        const Icon(Icons.logout),
                        const SizedBox(width: 12),
                        Text(strings.text('Sign out')),
                      ]),
                    ),
                  ],
                ),
              ],
            ),
            body: StreamBuilder<List<Complaint>>(
              stream: ComplaintService.instance.watchAll(),
              builder: (context, snapshot) {
                final complaints = snapshot.data ?? const <Complaint>[];
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    Text(strings.text('Choose a category to view its tickets'),
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 14),
                    if (snapshot.hasError)
                      Text(strings.text('Could not load reports')),
                    if (!snapshot.hasData && !snapshot.hasError)
                      const LinearProgressIndicator(),
                    LayoutBuilder(builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 600 ? 3 : 2;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _categories.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.35,
                        ),
                        itemBuilder: (context, index) {
                          final (category, icon) = _categories[index];
                          final count = category == 'Others · All categories'
                              ? complaints.length
                              : complaints
                                  .where((c) => c.category == category)
                                  .length;
                          return TweenAnimationBuilder<double>(
                            tween: Tween(begin: .92, end: 1),
                            duration: Duration(milliseconds: 220 + index * 45),
                            curve: Curves.easeOutBack,
                            builder: (context, scale, child) => Transform.scale(
                              scale: scale,
                              child: child,
                            ),
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AdminDashboardScreen(
                                      categoryFilter:
                                          category == 'Others · All categories'
                                              ? null
                                              : category,
                                    ),
                                  ),
                                ),
                                child: Ink(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: _cardGradients[index],
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Icon(
                                          icon,
                                          color: index.isEven
                                              ? AppTheme.teal
                                              : AppTheme.violet,
                                        ),
                                        Row(children: [
                                          Expanded(
                                            child: Text(
                                              strings.text(category),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w700),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text('$count',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleLarge
                                                  ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold)),
                                        ]),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ],
                );
              },
            ),
          );
        },
      );
}
