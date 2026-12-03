import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../l10n/app_strings.dart';
import 'brand_title.dart';

enum _ShellMenuAction { settings, signOut }

class AppShell extends StatelessWidget {
  const AppShell(
      {super.key,
      required this.title,
      required this.body,
      this.actions = const []});
  final String title;
  final Widget body;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      appBar: AppBar(
        title: BrandTitle(title: strings.text(title)),
        actions: [
          ...actions,
          PopupMenuButton<_ShellMenuAction>(
            tooltip: strings.text('More options'),
            onSelected: (action) async {
              if (action == _ShellMenuAction.settings) {
                Navigator.pushNamed(context, '/settings');
              } else {
                await AuthService.instance.signOut();
                if (context.mounted) {
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/', (_) => false);
                }
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _ShellMenuAction.settings,
                child: Row(children: [
                  const Icon(Icons.settings_outlined),
                  const SizedBox(width: 12),
                  Text(strings.text('Settings')),
                ]),
              ),
              PopupMenuItem(
                value: _ShellMenuAction.signOut,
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
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF7F7F8), Color(0xFFEDEEF0)],
          ),
        ),
        child: body,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: keyboardOpen
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.teal.withValues(alpha: .28),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: FloatingActionButton(
                  heroTag: 'raise-complaint-action',
                  tooltip: strings.text('Report'),
                  onPressed: () {
                    if (ModalRoute.of(context)?.settings.name != '/submit') {
                      Navigator.pushNamed(context, '/submit');
                    }
                  },
                  child: const Icon(Icons.add, size: 30),
                ),
              ),
            ),
      bottomNavigationBar: keyboardOpen
          ? null
          : SafeArea(
              top: false,
              child: Container(
                height: 76,
                decoration: BoxDecoration(
                  color: AppTheme.paper.withValues(alpha: .94),
                  border: const Border(top: BorderSide(color: AppTheme.line)),
                  boxShadow: [
                    BoxShadow(
                        color: const Color(0xFF222222).withValues(alpha: .07),
                        blurRadius: 18,
                        offset: const Offset(0, -5))
                  ],
                ),
                child: Row(children: [
                  Expanded(
                    child: _destination(
                      context,
                      icon: Icons.dashboard_rounded,
                      label: strings.text('Community'),
                      selected: _index(context) == 0,
                      onTap: () =>
                          Navigator.pushReplacementNamed(context, '/feed'),
                    ),
                  ),
                  const SizedBox(width: 76),
                  Expanded(
                    child: _destination(
                      context,
                      icon: Icons.assignment_rounded,
                      label: strings.text('My reports tab'),
                      selected: _index(context) == 1,
                      onTap: () =>
                          Navigator.pushReplacementNamed(context, '/my'),
                    ),
                  ),
                ]),
              ),
            ),
    );
  }

  Widget _destination(BuildContext context,
          {required IconData icon,
          required String label,
          required bool selected,
          required VoidCallback onTap}) =>
      InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFE8E9EB) : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: selected ? AppTheme.teal : AppTheme.muted),
              const SizedBox(height: 3),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: selected ? AppTheme.teal : AppTheme.muted,
                        fontWeight: FontWeight.w700,
                      )),
            ],
          ),
        ),
      );
  int _index(BuildContext c) {
    final r = ModalRoute.of(c)?.settings.name;
    return r == '/my'
        ? 1
        : r == '/submit'
            ? 2
            : 0;
  }
}
