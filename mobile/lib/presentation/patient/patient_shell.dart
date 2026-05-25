import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import 'patient_appointments_screen.dart';
import 'patient_home_screen.dart';
import 'patient_profile_screen.dart';
import 'patient_records_screen.dart';

/// Persistent bottom-navigation scaffold for the Patient app.
///
/// The five sub-routes (`/patient`, `/patient/appointments`,
/// `/patient/records`, `/patient/profile`) all reuse this same shell so
/// switching tabs feels instant and each tab keeps its own scroll/state via
/// the [IndexedStack].
class PatientShell extends ConsumerStatefulWidget {
  const PatientShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  ConsumerState<PatientShell> createState() => _PatientShellState();
}

class _PatientShellState extends ConsumerState<PatientShell> {
  late int _index = widget.initialIndex;

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = <_NavItem>[
      _NavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: l10n.home,
      ),
      _NavItem(
        icon: Icons.calendar_today_outlined,
        activeIcon: Icons.calendar_today_rounded,
        label: l10n.appointments,
      ),
      _NavItem(
        icon: Icons.description_outlined,
        activeIcon: Icons.description_rounded,
        label: l10n.records,
      ),
      _NavItem(
        icon: Icons.person_outline,
        activeIcon: Icons.person_rounded,
        label: l10n.profile,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          PatientHomeScreen(onNavigate: _go),
          const PatientAppointmentsScreen(),
          const PatientRecordsScreen(),
          const PatientProfileScreen(),
        ],
      ),
      bottomNavigationBar: _PatientBottomBar(
        index: _index,
        items: items,
        onTap: _go,
      ),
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

class _PatientBottomBar extends StatelessWidget {
  const _PatientBottomBar({
    required this.index,
    required this.items,
    required this.onTap,
  });

  final int index;
  final List<_NavItem> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDEFF3))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _Tab(
                    item: items[i],
                    selected: index == i,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
                size: 22,
              ),
            ),
          ),
          const SizedBox(height: 4),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
            child: Text(item.label),
          ),
        ],
      ),
    );
  }
}
