import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../home/home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  final PageController _pageCtrl = PageController();
  int _currentPage = 0;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  static const List<_OnboardingPage> _pages = [
    _OnboardingPage(icon: '🕯️', room: 'Welcome to Parlor Slide',
      title: 'Know each other\ndifferently',
      body: 'Most apps show you faces. We show you minds. Answer a few questions, discover who you actually connect with.',
      detail: null, color: Color(0xFFB8622A)),
    _OnboardingPage(icon: '🚪', room: 'Your privacy, your rules',
      title: 'Your parlor is\nyours alone',
      body: 'Nobody sees you until you invite them in. You\'re not on display — you\'re in control of who enters your space.',
      detail: 'Browse potential connections privately. They can\'t see you yet.',
      color: Color(0xFF7B5EA7)),
    _OnboardingPage(icon: '✨', room: 'Signal your interest',
      title: 'A glance.\nA raised glass.\nA nod.',
      body: 'When someone catches your attention, choose how bold to be. A subtle signal or something more direct.',
      detail: 'If they signal back, you\'re both in each other\'s Parlor.',
      color: Color(0xFF2E86AB)),
    _OnboardingPage(icon: '📖', room: 'The Study',
      title: 'Go deeper\ntogether',
      body: 'When a connection is worth exploring, invite them to The Study — where the questions get more interesting.',
      detail: 'From there, The Chaise awaits the connections truly worth pursuing.',
      color: Color(0xFF44BBA4)),
    _OnboardingPage(icon: '🛋️', room: 'The Chaise',
      title: 'Chase the\nconnection',
      body: 'The Chaise is where the most intimate conversations happen. The deepest questions, for the people worth knowing fully.',
      detail: 'You can even gift someone entry to the next room — anonymously or not.',
      color: Color(0xFFB8622A)),
  ];

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _fadeCtrl.forward();
  }

  @override
  void dispose() { _pageCtrl.dispose(); _fadeCtrl.dispose(); super.dispose(); }

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _pageCtrl.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    } else { _finish(); }
  }

  void _finish() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.bgSurface,
      body: FadeTransition(opacity: _fadeAnim, child: SafeArea(child: Column(children: [
        Align(alignment: Alignment.centerRight,
          child: Padding(padding: const EdgeInsets.fromLTRB(0, 12, 20, 0),
            child: _currentPage < _pages.length - 1
                ? GestureDetector(onTap: _finish,
                    child: Text('Skip', style: GoogleFonts.dmSans(
                      fontSize: 14, color: PSColors.textMuted,
                      decoration: TextDecoration.underline,
                      decorationColor: PSColors.textMuted)))
                : const SizedBox(height: 20))),
        Expanded(child: PageView.builder(
          controller: _pageCtrl,
          onPageChanged: (i) { setState(() => _currentPage = i); HapticFeedback.lightImpact(); },
          itemCount: _pages.length,
          itemBuilder: (_, i) => _PageContent(page: _pages[i]),
        )),
        Padding(padding: const EdgeInsets.fromLTRB(28, 16, 28, 32), child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pages.length, (i) {
              final active = i == _currentPage;
              return AnimatedContainer(duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: active ? 20 : 6, height: 6,
                decoration: BoxDecoration(
                  color: active ? _pages[_currentPage].color : PSColors.borderDefault,
                  borderRadius: BorderRadius.circular(3)));
            })),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _next,
            style: ElevatedButton.styleFrom(backgroundColor: _pages[_currentPage].color),
            child: Text(_currentPage < _pages.length - 1 ? 'Continue' : 'Enter the Parlor',
              style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF1A0E08)))),
        ])),
      ]))),
    );
  }
}

class _PageContent extends StatefulWidget {
  final _OnboardingPage page;
  const _PageContent({required this.page});
  @override
  State<_PageContent> createState() => _PageContentState();
}

class _PageContentState extends State<_PageContent> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _fade, child: SlideTransition(position: _slide,
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: widget.page.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: widget.page.color.withOpacity(0.3))),
            child: Text(widget.page.room, style: GoogleFonts.dmSans(
              fontSize: 12, fontWeight: FontWeight.w600,
              color: widget.page.color, letterSpacing: 0.5))),
          const SizedBox(height: 32),
          Text(widget.page.icon, style: const TextStyle(fontSize: 72)),
          const SizedBox(height: 32),
          Text(widget.page.title, textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(fontSize: 32, color: PSColors.textPrimary,
              fontWeight: FontWeight.w400, height: 1.2)),
          const SizedBox(height: 20),
          Text(widget.page.body, textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(fontSize: 16, color: PSColors.textSecondary, height: 1.7)),
          if (widget.page.detail != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: PSColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: widget.page.color.withOpacity(0.2))),
              child: Text(widget.page.detail!, textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(fontSize: 14, color: PSColors.textMuted,
                  fontStyle: FontStyle.italic, height: 1.6))),
          ],
        ]))));
  }
}

class _OnboardingPage {
  final String icon;
  final String room;
  final String title;
  final String body;
  final String? detail;
  final Color color;
  const _OnboardingPage({required this.icon, required this.room, required this.title,
    required this.body, required this.detail, required this.color});
}
