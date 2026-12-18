import 'package:flutter/material.dart';
import 'package:flutter_test_api/features/home/models/home_tab.dart';
import 'package:flutter_test_api/features/home/widgets/bottom_nav/bottom_nav_background.dart';
import 'package:flutter_test_api/features/home/widgets/bottom_nav/bottom_nav_center_button.dart';
import 'package:flutter_test_api/features/home/widgets/bottom_nav/bottom_nav_item.dart';

/// Thanh điều hướng footer: 4 tab thường + nút Quét QR nổi tròn ở giữa (kiểu Hunonic).
class HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const HomeBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const double _barHeight = 64;
  static const double _centerOverflow = 12;
  static const double _centerSlotWidth = 76;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    const centerTab = HomeTab.centerTab;

    return SizedBox(
      height: _barHeight + _centerOverflow + bottomInset,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          BottomNavBackground(
            height: _barHeight + bottomInset,
            bottomInset: bottomInset,
            child: Row(
              children: [
                for (final tab in HomeTab.values)
                  if (tab == centerTab)
                    const SizedBox(width: _centerSlotWidth)
                  else
                    Expanded(
                      child: BottomNavItem(
                        key: ValueKey('home_tab_${tab.index}'),
                        tab: tab,
                        isSelected: currentIndex == tab.index,
                        onTap: () => onTap(tab.index),
                      ),
                    ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            child: BottomNavCenterButton(
              key: ValueKey('home_tab_${centerTab.index}'),
              tab: centerTab,
              isSelected: currentIndex == centerTab.index,
              onTap: () => onTap(centerTab.index),
            ),
          ),
        ],
      ),
    );
  }
}
