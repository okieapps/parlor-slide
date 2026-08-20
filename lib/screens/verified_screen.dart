import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';

class VerifiedScreen extends StatelessWidget {
  final String firstName;
  const VerifiedScreen({super.key, required this.firstName});

  @override
  Widget build(BuildContext context) {
    final name = firstName.isNotEmpty ? firstName : 'there';
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(children: [
            Padding(padding: const EdgeInsets.symmetric(vertical: 14),
              child: PSStepIndicator(total: 3, current: 2)),
            const Spacer(flex: 2),
            const PSSuccessRing(),
            const SizedBox(height: 24),
            Text("You're in, $name.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 10),
            Text('Number verified. Time to build\nyour Parlor Slide profile.',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(fontSize: 15, color: PSColors.textSecondary, height: 1.6)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: PSColors.bgCard, borderRadius: BorderRadius.circular(20),
                border: Border.all(color: PSColors.borderSubtle)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.check_circle_outline_rounded, size: 13, color: PSColors.success),
                const SizedBox(width: 6),
                Text('Account created · phone verified',
                  style: GoogleFonts.dmSans(fontSize: 11, color: PSColors.textMuted)),
              ]),
            ),
            const Spacer(flex: 3),
            ElevatedButton(
              onPressed: () {
                // TODO: Navigate to profile setup
              },
              child: const Text('Build my profile')),
            const SizedBox(height: 32),
          ]),
        ),
      ),
    );
  }
}
