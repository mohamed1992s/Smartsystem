import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import 'doctor_appointments_screen.dart';
import 'doctor_dashboard_screen.dart';
import 'doctor_profile_screen.dart';
import 'doctor_schedule_screen.dart';

/// Persistent bottom-navigation scaffold for the Doctor section.
///
/// Renders one of four tabs (Home, Patients/Appointments, Schedule, Profile)
/// with an `IndexedStack` so each tab keeps its scroll/state when the user
/// switches between them. The center "+" button is a quick action that pushes
/// the doctor to the appointments tab where they can pick a patient before
/// creating something.
class DoctorShell extends ConsumerStatefulWidget {
  const DoctorShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  ConsumerState<DoctorShell> createState() => _DoctorShellState();
}

class _DoctorShellState extends ConsumerState<DoctorShell> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final items = <_NavItem>[
      _NavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
        label: l10n.home,
      ),
      _NavItem(
        icon: Icons.people_alt_outlined,
        activeIcon: Icons.people_alt,
        label: l10n.patients,
      ),
      _NavItem(
        icon: Icons.calendar_today_outlined,
        activeIcon: Icons.calendar_today,
        label: l10n.schedule,
      ),
      _NavItem(
        icon: Icons.person_outline,
        activeIcon: Icons.person,
        label: l10n.profile,
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: const [
          DoctorDashboardScreen(),
          DoctorAppointmentsScreen(),
          DoctorScheduleScreen(),
          DoctorProfileScreen(),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        height: 60,
        width: 60,
        child: FloatingActionButton(
          shape: const CircleBorder(),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 4,
          onPressed: () => _showQuickActions(context),
          child: const Icon(Icons.add, size: 30),
        ),
      ),
      bottomNavigationBar: _DoctorBottomBar(
        index: _index,
        items: items,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }

  void _showQuickActions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.dashboard_customize_outlined),
                  title: const Text('Follow-up dashboard'),
                  subtitle: const Text(
                    'Patients ranked by risk after discharge.',
                  ),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    context.push('/doctor/follow-up');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.add_chart_outlined),
                  title: const Text('New follow-up plan'),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    context.push('/doctor/follow-up/new');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.qr_code_scanner_outlined),
                  title: const Text('Scan patient QR'),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    context.push('/doctor/scan');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: const Text('Medical Articles'),
                  subtitle:
                      const Text('Create and manage encyclopedia content.'),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    context.push('/doctor/medical-articles');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.bloodtype_outlined),
                  title: const Text('Blood Bank'),
                  subtitle: const Text(
                    'View stock and submit patient requests.',
                  ),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    context.push('/blood-bank');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.warning_amber_outlined),
                  title: const Text('Risk alerts'),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    context.push('/doctor/alerts');
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.people_alt_outlined),
                  title: const Text('Pick a patient'),
                  subtitle: const Text(
                    'Choose a patient to create an appointment, prescription '
                    'or update condition.',
                  ),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    setState(() => _index = 1);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('View today\'s schedule'),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    setState(() => _index = 2);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Open notifications'),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    context.push('/doctor/notifications');
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class _DoctorBottomBar extends StatelessWidget {
  const _DoctorBottomBar({
    required this.index,
    required this.items,
    required this.onTap,
  });

  final int index;
  final List<_NavItem> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BottomAppBar(
      height: 76,
      padding: EdgeInsets.zero,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      color: scheme.surface,
      surfaceTintColor: scheme.surface,
      elevation: 8,
      child: Row(
        children: [
          _Tab(item: items[0], selected: index == 0, onTap: () => onTap(0)),
          _Tab(item: items[1], selected: index == 1, onTap: () => onTap(1)),
          const SizedBox(width: 60), // notch space
          _Tab(item: items[2], selected: index == 2, onTap: () => onTap(2)),
          _Tab(item: items[3], selected: index == 3, onTap: () => onTap(3)),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.selected, required this.onTap});

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected
        ? scheme.primary
        : scheme.onSurfaceVariant.withValues(alpha: 0.7);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: selected
                      ? scheme.primary.withValues(alpha: 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 180),
                  scale: selected ? 1.06 : 1,
                  child: Icon(
                    selected ? item.activeIcon : item.icon,
                    color: color,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                style: TextStyle(
                  color: color,
                  fontSize: 10.5,
                  height: 1.1,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 13,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
