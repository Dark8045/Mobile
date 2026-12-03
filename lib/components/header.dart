import 'package:flutter/material.dart';

import '../app_state.dart';

class CarePulseHeader extends StatelessWidget {
  const CarePulseHeader({required this.onNavigate, super.key});

  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final state = CarePulseScope.of(context);
    final user = state.user;
    final initials = user == null
        ? ''
        : '${user.firstName.isNotEmpty ? user.firstName[0] : ''}${user.lastName.isNotEmpty ? user.lastName[0] : ''}'
              .toUpperCase();
    final isHome = state.currentPath == '/';

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final foreground = state.darkMode
            ? const Color(0xFFF5EADB)
            : const Color(0xFF172638);
        return Container(
          decoration: BoxDecoration(
            color: state.headerColor.withValues(alpha: isHome ? 0.72 : 0.96),
            border: Border(
              bottom: BorderSide(
                color: state.accentColor.withValues(alpha: 0.3),
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                  tooltip: state.translate(
                    state.isNavVisible ? 'Close navigation' : 'Open navigation',
                  ),
                  onPressed: state.toggleNav,
                  icon: Icon(
                    state.isNavVisible ? Icons.close : Icons.menu,
                    color: foreground,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.05),
                    side: BorderSide(
                      color: state.accentColor.withValues(alpha: 0.7),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              IgnorePointer(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'CarePulse',
                    style: TextStyle(
                      color: state.accentColor,
                      fontSize: MediaQuery.sizeOf(context).width < 600
                          ? 30
                          : 46,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1,
                      shadows: const [
                        Shadow(
                          color: Colors.black38,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: state.isRtl
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  children: [
                    IconButton(
                      tooltip: state.translate('Notifications'),
                      onPressed: () => onNavigate('/notifications'),
                      icon: const Icon(Icons.notifications_none),
                      color: foreground,
                    ),
                    if (isHome)
                      IconButton(
                        tooltip: state.translate(
                          state.isViewLocked ? 'Lock view' : 'Unlock view',
                        ),
                        onPressed: state.toggleViewLock,
                        icon: Icon(
                          state.isViewLocked ? Icons.lock : Icons.lock_open,
                          color: foreground,
                        ),
                      ),
                    if (user != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 4),
                        child: IconButton(
                          tooltip: '${user.firstName} ${user.lastName}',
                          onPressed: () => onNavigate(
                            '/dashboard/${user.roleName.toLowerCase()}',
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: state.accentColor,
                            foregroundColor: foreground,
                          ),
                          icon: Text(
                            initials.isEmpty ? '?' : initials,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
