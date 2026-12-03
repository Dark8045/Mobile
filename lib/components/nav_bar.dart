import 'package:flutter/material.dart';

import '../app_state.dart';

class CarePulseNavBar extends StatelessWidget {
  const CarePulseNavBar({required this.onNavigate, super.key});

  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    final user = state.user;
    final role = user?.roleName;
    final isAdmin = role == 'Admin' || role == 'Owner';

    final links = <_NavLink>[
      _NavLink('Login', '/L', Icons.login),
      _NavLink('Home', '/', Icons.home),
      _NavLink('Anatomy', '/AN', Icons.biotech),
      _NavLink('Request care', '/request-care', Icons.medical_services),
      _NavLink(
        'My active care visits',
        '/my-active-care-visits',
        Icons.event_available,
      ),
      _NavLink('Care dispatch', '/dispatch', Icons.playlist_add_check),
      if (role == 'Patient') ...[
        _NavLink(
          'Medical profile',
          '/medical-profile',
          Icons.health_and_safety,
        ),
        _NavLink('Billing', '/billing', Icons.payments),
        _NavLink('Medications', '/medications', Icons.medication),
        _NavLink('Items & equipment', '/items', Icons.shopping_cart),
        _NavLink('Emergency', '/emergency', Icons.emergency),
      ],
      if (role == 'Caregiver') ...[
        _NavLink('Earnings & payouts', '/billing', Icons.payments),
        _NavLink(
          'Coverage & availability',
          '/caregiver/service-zones',
          Icons.place,
        ),
        _NavLink('Medication administration', '/medications', Icons.medication),
        _NavLink('Emergency router', '/emergency', Icons.emergency),
      ],
      if (user != null)
        _NavLink('Notifications', '/notifications', Icons.notifications_active),
      _NavLink('About', '/A', Icons.info_outline),
      if (isAdmin) ...[
        _NavLink('Admin dashboard', '/dashboard/admin', Icons.dashboard),
        _NavLink('User management', '/admin/users', Icons.manage_accounts),
        _NavLink('Safety operations', '/admin/dashboard', Icons.report_problem),
        _NavLink('Messages', '/M', Icons.message),
      ],
      _NavLink('Settings', '/S', Icons.settings),
      if (user != null)
        _NavLink('Security', '/settings/security', Icons.security),
    ];

    return Material(
      color: state.headerColor.withValues(alpha: 0.95),
      elevation: 12,
      child: Directionality(
        textDirection: state.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 12),
          itemCount: links.length,
          separatorBuilder: (_, _) => const SizedBox(height: 2),
          itemBuilder: (context, index) {
            final link = links[index];
            final selected = state.currentPath == link.path;
            return _NavItem(
              link: link,
              selected: selected,
              translate: state.translate,
              onTap: () => onNavigate(link.path),
            );
          },
        ),
      ),
    );
  }
}

class _NavLink {
  const _NavLink(this.label, this.path, this.icon);

  final String label;
  final String path;
  final IconData icon;
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.link,
    required this.selected,
    required this.translate,
    required this.onTap,
  });

  final _NavLink link;
  final bool selected;
  final String Function(String) translate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    final accent = state.accentColor;
    final foreground = state.darkMode
        ? const Color(0xFFF5EADB)
        : const Color(0xFF172638);
    return Material(
      color: selected ? accent.withValues(alpha: 0.12) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border(
              left: const BorderSide(color: Colors.transparent, width: 4),
              right: BorderSide(
                color: selected ? accent : Colors.transparent,
                width: 4,
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(link.icon, color: accent, size: 21),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  translate(link.label),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? accent : foreground,
                    fontWeight: FontWeight.w600,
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
