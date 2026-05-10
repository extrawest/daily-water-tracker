import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/common/assets.dart';
import 'package:flutter_bloc_project_starter/features/main_nav/cubit/main_nav_cubit.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

const String _kBottomNavStatisticsPng = 'assets/images/ic_statistics_nav_bar.png';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentTab,
    required this.onSelectTab,
    required this.onTapAdd,
    required this.onLongPressAdd,
  });

  final MainTab currentTab;
  final ValueChanged<MainTab> onSelectTab;
  final VoidCallback onTapAdd;
  final VoidCallback onLongPressAdd;

  static const double _edgeGap = 10;
  static const double _pillHorizontal = 16;
  static const double _pillHeight = 62;
  static const double _pillRadius = 28;
  static const double _fabSize = 92;
  static const double _fabRadius = 32;

  static double reservedHeight(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return _fabSize + _edgeGap * 2 + bottomInset;
  }

  /// Top of pill measured from the overlay stack bottom — matches [HomeTabScreen] layout.
  static double pillTopOffsetFromOverlayBottom(BuildContext context) =>
      _pillAnchorBottom(context) + _pillHeight;

  static double _pillAnchorBottom(BuildContext context) =>
      math.max(0.0, _pillAnchorBase - _navDownPx(context));

  static const double _pillAnchorBase =
      _edgeGap + (_fabSize - _pillHeight) / 2;

  /// Subtle shift toward the physical bottom on iOS (SafeArea sits high vs Android).
  static double _navDownPx(BuildContext context) {
    if (kIsWeb) return 0;
    return defaultTargetPlatform == TargetPlatform.iOS ? 10 : 0;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final down = _navDownPx(context);

    return SafeArea(
      top: false,
      child: SizedBox(
        height: AppBottomNavBar._fabSize + _edgeGap * 2 + bottomInset,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Positioned(
              left: _pillHorizontal,
              right: _pillHorizontal,
              bottom: _pillAnchorBottom(context),
              child: _Pill(
                height: _pillHeight,
                child: Row(
                  children: [
                    Expanded(
                      child: _NavItem(
                        label: 'Statistics',
                        selected: currentTab == MainTab.statistics,
                        icon: Image.asset(
                          _kBottomNavStatisticsPng,
                          width: 22,
                          height: 22,
                          excludeFromSemantics: true,
                          filterQuality: FilterQuality.high,
                        ),
                        onTap: () => onSelectTab(MainTab.statistics),
                      ),
                    ),
                    const SizedBox(width: _fabSize + 12),
                    Expanded(
                      child: _NavItem(
                        label: 'Account',
                        selected: currentTab == MainTab.account,
                        icon: Image.asset(
                          icAccountBlack,
                          width: 22,
                          height: 22,
                          color: brandBlue,
                          filterQuality: FilterQuality.high,
                        ),
                        onTap: () => onSelectTab(MainTab.account),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: math.max(0.0, _edgeGap - down),
              child: GestureDetector(
                onTap: onTapAdd,
                onLongPress: onLongPressAdd,
                child: _PlusButton(
                  selected: currentTab == MainTab.home,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.child, required this.height});

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppBottomNavBar._pillRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppBottomNavBar._pillRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: child,
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.selected,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w700,
      color: selected
          ? brandBlue
          : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.9),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(height: 4),
              Text(
                label,
                style: labelStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlusButton extends StatelessWidget {
  const _PlusButton({required this.selected});

  final bool selected;

  static const List<Color> _fabGradient = [
    Color(0xFF58ADF5),
    Color(0xFF0178D9),
  ];

  static const List<BoxShadow> _fabShadows = [
    BoxShadow(
      color: Color(0x0C000000),
      blurRadius: 12,
      offset: Offset(0, 6),
    ),
    BoxShadow(
      color: Color(0xD00178D9),
      blurRadius: 20,
      spreadRadius: -19,
      offset: Offset(0, 15),
    ),
    BoxShadow(
      color: Color(0x660178D9),
      blurRadius: 34,
      spreadRadius: -22,
      offset: Offset(0, 19),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: AppBottomNavBar._fabSize,
      height: AppBottomNavBar._fabSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppBottomNavBar._fabRadius),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _fabGradient,
        ),
        boxShadow: _fabShadows,
      ),
      child: const Icon(Icons.add, color: Colors.white, size: 60),
    );
  }
}
