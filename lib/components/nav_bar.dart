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

class _NavItem extends StatefulWidget {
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
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late final AnimationController _hoverAnimation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  @override
  void dispose() {
    _hoverAnimation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    final accent = state.accentColor;
    final highlighted = widget.selected || _hovered;
    final foreground = state.darkMode
        ? const Color(0xFFF5EADB)
        : const Color(0xFF172638);
    _hoverAnimation.duration = Duration(
      milliseconds: state.reduceMotion ? 0 : 300,
    );

    return MouseRegion(
      onEnter: (_) {
        setState(() => _hovered = true);
        _hoverAnimation.forward();
      },
      onExit: (_) {
        setState(() => _hovered = false);
        _hoverAnimation.reverse();
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(

          onTap: widget.onTap,
          child: SizedBox(
            height: 48,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (widget.selected)
                  ColoredBox(color: accent.withValues(alpha: 0.12)),
                ClipRect(
                  child: AnimatedBuilder(
                    animation: _hoverAnimation,
                    builder: (context, _) => Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: Curves.easeInOut.transform(
                          _hoverAnimation.value,
                        ),
                        heightFactor: 1,
                        child: ColoredBox(
                          color: accent.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: BorderDirectional(
                      start: BorderSide(
                        color: highlighted ? accent : Colors.transparent,
                        width: 4,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(widget.link.icon, color: accent, size: 21),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          widget.translate(widget.link.label),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: highlighted ? accent : foreground,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
