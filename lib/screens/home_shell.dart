import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../widgets/app_icons.dart';
import 'courses/courses_screen.dart';
import 'home/home_screen.dart';
import 'mentor/mentor_screen.dart';
import 'profile/profile_screen.dart';
import 'progress/progress_screen.dart';

/// Tab order of the bottom bar.
class HomeTabs {
  static const home = 0;
  static const courses = 1;
  static const mentor = 2;
  static const progress = 3;
  static const profile = 4;
}

/// Height of the tab bar without the home-indicator inset. Screens add it
/// to their bottom padding so the last item is not hidden under the bar.
const double kTabBarHeight = 50;

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _Destination {
  const _Destination(this.icon, this.activeIcon, this.label);

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class _HomeShellState extends State<HomeShell> {
  int _tab = HomeTabs.home;

  void _open(int tab) {
    if (tab == _tab) return;
    HapticFeedback.selectionClick();
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeScreen(onOpenTab: _open),
      const CoursesScreen(),
      const MentorScreen(inTabs: true),
      const ProgressScreen(),
      const ProfileScreen(),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: _tab,
          children: [
            for (var i = 0; i < tabs.length; i++) _TabFade(active: i == _tab, child: tabs[i]),
          ],
        ),
        bottomNavigationBar: _TabBar(index: _tab, onSelect: _open),
      ),
    );
  }
}

/// Short cross-fade each time a tab becomes the visible one.
class _TabFade extends StatefulWidget {
  const _TabFade({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<_TabFade> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 220), value: widget.active ? 1 : 0);

  @override
  void didUpdateWidget(covariant _TabFade old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: CurvedAnimation(parent: _c, curve: Curves.easeOut), child: widget.child);
  }
}

/// iOS-style tab bar: translucent material with a hairline on top, an icon
/// over a small label per tab, system blue for the selected one.
class _TabBar extends StatelessWidget {
  const _TabBar({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final destinations = [
      _Destination(AppIcons.house, AppIcons.houseFill, 'Asosiy'),
      _Destination(AppIcons.bookOpen, AppIcons.bookOpenFill, 'Kurslar'),
      _Destination(AppIcons.chatsCircle, AppIcons.chatsCircleFill, 'Mentor'),
      _Destination(AppIcons.chartBar, AppIcons.chartBarFill, 'Natijalar'),
      _Destination(AppIcons.userCircle, AppIcons.userCircleFill, 'Profil'),
    ];
    final bottom = MediaQuery.paddingOf(context).bottom;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          height: kTabBarHeight + bottom,
          padding: EdgeInsets.only(bottom: bottom),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9).withValues(alpha: 0.86),
            border: const Border(top: BorderSide(color: Color(0x33000000), width: 0.33)),
          ),
          child: Row(
            children: [
              for (var i = 0; i < destinations.length; i++)
                Expanded(
                  child: _TabItem(
                    destination: destinations[i],
                    selected: i == index,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({required this.destination, required this.selected, required this.onTap});

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accent : const Color(0xFF8E8E93);
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Glyph(selected ? destination.activeIcon : destination.icon, size: 25, color: color),
              const SizedBox(height: 2),
              Text(
                destination.label,
                maxLines: 1,
                style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 0.1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
