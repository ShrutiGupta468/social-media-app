import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/global_mini_player.dart';
import '../../../../core/theme/app_styles.dart';

class ShellLayout extends StatelessWidget {
  final Widget child;

  const ShellLayout({required this.child, super.key});

  int _getSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/feed')) return 0;
    if (location.startsWith('/explore')) return 1;
    if (location.startsWith('/create-post')) return 2;
    if (location.startsWith('/reels')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/feed');
        break;
      case 1:
        context.go('/explore');
        break;
      case 2:
        context.go('/create-post');
        break;
      case 3:
        context.go('/reels');
        break;
      case 4:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _getSelectedIndex(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true, // Allows content to show behind glass navigation bar
      body: Stack(
        children: [
          // Screen contents
          Positioned.fill(
            child: Padding(
              // Add padding at bottom to prevent overlap with floating navigation bar
              padding: const EdgeInsets.only(bottom: 85),
              child: child,
            ),
          ),
          
          // Overlay floating navigation controls
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Persistent miniplayer slides in here
                const GlobalMiniPlayer(),
                
                // Floating custom glass navigation bar
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: AppStyles.glassCard(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    radius: AppStyles.radiusLG,
                    borderColor: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                    fillColor: isDark ? const Color(0xCC13131A) : const Color(0xCCEFEFF5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildNavItem(context, 0, Icons.home_filled, Icons.home_outlined, selectedIndex),
                        _buildNavItem(context, 1, Icons.search_rounded, Icons.search_rounded, selectedIndex),
                        _buildNavItem(context, 2, Icons.add_box_rounded, Icons.add_box_outlined, selectedIndex),
                        _buildNavItem(context, 3, Icons.play_circle_filled_rounded, Icons.play_circle_outline_rounded, selectedIndex),
                        _buildNavItem(context, 4, Icons.person_rounded, Icons.person_outline_rounded, selectedIndex),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, IconData selectedIcon, IconData unselectedIcon, int selectedIndex) {
    final isSelected = index == selectedIndex;

    return InkWell(
      onTap: () => _onItemTapped(index, context),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: isSelected
                  ? ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: Icon(
                        selectedIcon,
                        size: 26,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      unselectedIcon,
                      size: 26,
                      color: Colors.grey.withOpacity(0.6),
                    ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 3,
              width: isSelected ? 14 : 0,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(1.5),
                gradient: const LinearGradient(
                  colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
