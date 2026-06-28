import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_spacing.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _page = 0;

  static const _pages = [
    _OnboardPage(
      imageUrl: 'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?w=1200&q=85&fit=crop',
      tagline: 'CURATED FOR YOU',
      headline: 'Products that\nrespect your time',
      body: 'No noise, no clutter. Every product is selected for quality, longevity, and honest value.',
    ),
    _OnboardPage(
      imageUrl: 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=1200&q=85&fit=crop',
      tagline: 'MATERIALS MATTER',
      headline: 'Crafted to last\nyears, not seasons',
      body: 'We work with makers who believe that what something is made from is as important as how it looks.',
    ),
    _OnboardPage(
      imageUrl: 'https://images.unsplash.com/photo-1523381210434-271e8be1f52b?w=1200&q=85&fit=crop',
      tagline: 'YOUR WARDROBE',
      headline: 'A place for\neverything essential',
      body: 'Save favorites, track orders, and discover new pieces tailored to your preferences.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _pages.length - 1;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-bleed page view
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => _OnboardPageView(data: _pages[i]),
          ),
          // Gradient overlay at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.55,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.85),
                    Colors.black.withValues(alpha: 0.95),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          // Content overlay
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  0,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Page indicators
                    SmoothPageIndicator(
                      controller: _pageController,
                      count: _pages.length,
                      effect: const ExpandingDotsEffect(
                        dotHeight: 3,
                        dotWidth: 12,
                        expansionFactor: 3,
                        spacing: 5,
                        activeDotColor: Colors.white,
                        dotColor: Color(0x55FFFFFF),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    // Tag line
                    Text(
                      _pages[_page].tagline,
                      style: const TextStyle(
                        color: Color(0xAAFFFFFF),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 2.5,
                      ),
                    ).animate(key: ValueKey('tag-$_page')).fadeIn(duration: 300.ms),
                    const SizedBox(height: AppSpacing.sm),
                    // Headline
                    Text(
                      _pages[_page].headline,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w300,
                        letterSpacing: -0.5,
                        height: 1.2,
                      ),
                    )
                        .animate(key: ValueKey('head-$_page'))
                        .fadeIn(duration: 350.ms)
                        .slideY(begin: 0.15, end: 0, duration: 350.ms, curve: Curves.easeOut),
                    const SizedBox(height: AppSpacing.md),
                    // Body
                    Text(
                      _pages[_page].body,
                      style: const TextStyle(
                        color: Color(0xCCFFFFFF),
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                        height: 1.6,
                      ),
                    ).animate(key: ValueKey('body-$_page')).fadeIn(delay: 100.ms, duration: 350.ms),
                    const SizedBox(height: AppSpacing.xxl),
                    // Buttons
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              if (isLast) {
                                context.go('/main');
                              } else {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                );
                              }
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              minimumSize: const Size(double.infinity, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                letterSpacing: 0.2,
                              ),
                            ),
                            child: Text(isLast ? 'Start Shopping' : 'Continue'),
                          ),
                        ),
                        if (!isLast) ...[
                          const SizedBox(width: AppSpacing.md),
                          TextButton(
                            onPressed: () => context.go('/main'),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xAAFFFFFF),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.base,
                                vertical: AppSpacing.base,
                              ),
                            ),
                            child: const Text(
                              'Skip',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardPage {
  final String imageUrl;
  final String tagline;
  final String headline;
  final String body;

  const _OnboardPage({
    required this.imageUrl,
    required this.tagline,
    required this.headline,
    required this.body,
  });
}

class _OnboardPageView extends StatelessWidget {
  final _OnboardPage data;

  const _OnboardPageView({required this.data});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      data.imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return Container(color: AppColors.textTertiaryLight);
      },
    );
  }
}
