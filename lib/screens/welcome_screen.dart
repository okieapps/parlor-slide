import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'registration_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fade  = CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.7));
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.7, curve: Curves.easeOut)));
    _ctrl.forward();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  void _go({required bool isNew}) {
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (_, a, __) => RegistrationScreen(isNewUser: isNew),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero).animate(anim),
          child: child,
        ),
      ),
      transitionDuration: const Duration(milliseconds: 320),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Spacer(flex: 3),
                  const PSLogoMark(size: 62),
                  const SizedBox(height: 22),
                  const PSWordmark(fontSize: 34),
                  const SizedBox(height: 10),
                  Text('know each other differently',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 14, fontStyle: FontStyle.italic, color: PSColors.textMuted)),
                  const Spacer(flex: 4),
                  ElevatedButton(onPressed: () => _go(isNew: true), child: const Text('Create account')),
                  const SizedBox(height: 10),
                  OutlinedButton(onPressed: () => _go(isNew: false), child: const Text('Sign in')),
                  const SizedBox(height: 28),
                  Text('By continuing you agree to our Terms of Service\nand Privacy Policy · parlorslide.com',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(fontSize: 11, color: PSColors.textMuted, height: 1.7)),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
