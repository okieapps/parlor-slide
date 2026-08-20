import 'package:flutter/material.dart';
import '../../theme/theme.dart';

class WelcomeScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const WelcomeScreen({super.key, required this.onComplete});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _controller = PageController();
  int _page = 0;

  final _pages = const [
    _OnboardingPage(
      icon: '🚪',
      title: 'Your Parlor Is Yours Alone',
      subtitle: 'Nobody sees you until you invite them in. You control who enters your space.',
      accent: PSColors.copper,
    ),
    _OnboardingPage(
      icon: '✨',
      title: 'Answer Questions,\nDiscover Connections',
      subtitle: 'We find people whose answers align with yours. Compatibility before chemistry.',
      accent: PSColors.copper,
    ),
    _OnboardingPage(
      icon: '🥂',
      title: 'Signal Your Interest',
      subtitle: 'A Glance, a Raised Glass, or a Nod. Your choice how bold to be.',
      accent: PSColors.copper,
    ),
    _OnboardingPage(
      icon: '🪑',
      title: 'Invite Them In',
      subtitle: 'When you\'re ready, open your Parlor to them. Now the conversation begins.',
      accent: PSColors.copper,
    ),
    _OnboardingPage(
      icon: '🛋️',
      title: 'Go Deeper Together',
      subtitle: 'The Study and The Chaise are for the connections worth exploring further.',
      accent: PSColors.copper,
    ),
  ];

  void _next() {
    if (_page < _pages.length - 1) {
      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: widget.onComplete,
                child: Text(
                  'Skip',
                  style: TextStyle(color: PSColors.textMuted, fontSize: 16),
                ),
              ),
            ),
            
            // Pages
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _pages[i],
              ),
            ),
            
            // Dots
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (i) => Container(
                  width: _page == i ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: _page == i ? PSColors.copper : PSColors.walnut.withOpacity(0.3),
                  ),
                )),
              ),
            ),
            
            // Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PSColors.copper,
                    foregroundColor: PSColors.cream,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    _page < _pages.length - 1 ? 'Continue' : 'Get Started',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final Color accent;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 80)),
          const SizedBox(height: 40),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Playfair Display',
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: PSColors.cream,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              color: PSColors.textMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
