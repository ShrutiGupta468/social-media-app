import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/app_theme.dart';
import '../../../../core/theme/app_styles.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _slides = [
    {
      'title': 'Vivid Feeds',
      'desc': 'Share high-definition image carousels, apply professional filters, and discover what your circles are up to.',
      'icon': 'photo_library_rounded',
      'bg': 'https://images.unsplash.com/photo-1550684848-fac1c5b4e853?w=600&q=80',
    },
    {
      'title': 'Dynamic Reels',
      'desc': 'Stream immersive full-screen vertical videos with smart preloading and smooth swipe interactions.',
      'icon': 'play_circle_fill_rounded',
      'bg': 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=600&q=80',
    },
    {
      'title': 'Spatial Audios',
      'desc': 'Upload voice waves, stream custom audios, and listen using our integrated mini player.',
      'icon': 'mic_external_on_rounded',
      'bg': 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=600&q=80',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Dynamic Background Image Carousel (low opacity)
          PageView.builder(
            controller: _pageController,
            onPageChanged: (idx) => setState(() => _currentPage = idx),
            itemCount: _slides.length,
            itemBuilder: (context, idx) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    _slides[idx]['bg']!,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          (isDark ? AppTheme.darkBg : AppTheme.lightBg).withOpacity(0.4),
                          (isDark ? AppTheme.darkBg : AppTheme.lightBg).withOpacity(0.95),
                          isDark ? AppTheme.darkBg : AppTheme.lightBg,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // Main Slides Content Layout
          SafeArea(
            child: Column(
              children: [
                const Spacer(),
                
                // Active slide details card
                SizedBox(
                  height: 300,
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (val) {},
                    itemCount: _slides.length,
                    itemBuilder: (context, idx) {
                      final slide = _slides[idx];
                      IconData iconData;
                      switch (slide['icon']) {
                        case 'play_circle_fill_rounded':
                          iconData = Icons.play_circle_fill_rounded;
                          break;
                        case 'mic_external_on_rounded':
                          iconData = Icons.mic_external_on_rounded;
                          break;
                        default:
                          iconData = Icons.photo_library_rounded;
                      }

                      return Padding(
                        padding: AppStyles.paddingLG,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: AppStyles.paddingMD,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                              ),
                              child: Icon(
                                iconData,
                                size: 48,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                            const SizedBox(height: 24),
                            Text(
                              slide['title']!,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              slide['desc']!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.white60 : Colors.black54,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Bullet Page Indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_slides.length, (index) {
                    final active = _currentPage == index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: active ? 24 : 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: active
                            ? Theme.of(context).colorScheme.primary
                            : (isDark ? Colors.white30 : Colors.black26),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 40),

                // Call to Action Buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppStyles.radiusMD),
                          gradient: AppTheme.primaryGradient,
                        ),
                        child: ElevatedButton(
                          onPressed: () => context.push('/register'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppStyles.radiusMD),
                            ),
                          ),
                          child: const Text(
                            'Get Started',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ).animate().fadeIn(delay: 400.ms),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => context.push('/login'),
                        child: Text(
                          'Already have an account? Sign In',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ).animate().fadeIn(delay: 500.ms),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
