import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';

class PSLogoMark extends StatelessWidget {
  final double size;
  const PSLogoMark({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: PSColors.ember,
        borderRadius: BorderRadius.circular(size * 0.26),
      ),
      child: CustomPaint(painter: _SliderLogoPainter()),
    );
  }
}

class _SliderLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Track background - wider and more visible
    final trackPaint = Paint()
      ..color = const Color(0xFF2A1206).withOpacity(0.4)
      ..strokeWidth = size.height * 0.08
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width * 0.15, cy), Offset(size.width * 0.85, cy), trackPaint);

    // Active track - the filled portion
    final activePaint = Paint()
      ..color = const Color(0xFF2A1206).withOpacity(0.85)
      ..strokeWidth = size.height * 0.08
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width * 0.15, cy), Offset(size.width * 0.55, cy), activePaint);

    // Thumb outer ring
    canvas.drawCircle(Offset(size.width * 0.55, cy), size.width * 0.18,
        Paint()..color = const Color(0xFF2A1206));
    // Thumb inner dot
    canvas.drawCircle(Offset(size.width * 0.55, cy), size.width * 0.09,
        Paint()..color = PSColors.ember);
  }

  @override
  bool shouldRepaint(_) => false;
}

class PSWordmark extends StatelessWidget {
  final double fontSize;
  const PSWordmark({super.key, this.fontSize = 32});

  @override
  Widget build(BuildContext context) {
    return Text('Parlor Slide',
      style: GoogleFonts.playfairDisplay(
        fontSize: fontSize, fontWeight: FontWeight.w400,
        color: PSColors.textPrimary, letterSpacing: 0.02));
  }
}

class PSFieldLabel extends StatelessWidget {
  final String text;
  const PSFieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text.toUpperCase(),
        style: GoogleFonts.dmSans(
          fontSize: 10, fontWeight: FontWeight.w500,
          color: PSColors.textPrimary.withOpacity(0.7), letterSpacing: 1.2)),
    );
  }
}

class PSStepIndicator extends StatelessWidget {
  final int total;
  final int current;
  const PSStepIndicator({super.key, required this.total, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 20 : 5,
          height: 4,
          decoration: BoxDecoration(
            color: active ? PSColors.ember : PSColors.borderDefault,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}

class PSLabeledDivider extends StatelessWidget {
  final String label;
  const PSLabeledDivider(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(children: [
        const Expanded(child: Divider(color: PSColors.borderSubtle, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(label,
            style: GoogleFonts.dmSans(fontSize: 11, color: PSColors.textMuted, letterSpacing: 0.06)),
        ),
        const Expanded(child: Divider(color: PSColors.borderSubtle, thickness: 1)),
      ]),
    );
  }
}

class PSBackButton extends StatelessWidget {
  final VoidCallback onTap;
  const PSBackButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.chevron_left_rounded, color: PSColors.textMuted, size: 20),
          Text('Back', style: GoogleFonts.dmSans(fontSize: 14, color: PSColors.textMuted)),
        ]),
      ),
    );
  }
}

class PSCheckboxRow extends StatelessWidget {
  final bool value;
  final String label;
  final ValueChanged<bool?> onChanged;
  const PSCheckboxRow({super.key, required this.value, required this.label, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Row(children: [
        Checkbox(value: value, onChanged: onChanged),
        const SizedBox(width: 8),
        Text(label, style: GoogleFonts.dmSans(fontSize: 14, color: PSColors.textSecondary)),
      ]),
    );
  }
}

class PSSuccessRing extends StatefulWidget {
  const PSSuccessRing({super.key});

  @override
  State<PSSuccessRing> createState() => _PSSuccessRingState();
}

class _PSSuccessRingState extends State<PSSuccessRing> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        width: 80, height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: PSColors.ember, width: 1.5),
        ),
        child: const Icon(Icons.check_rounded, color: PSColors.ember, size: 38),
      ),
    );
  }
}

class PSLoadingButton extends StatelessWidget {
  final bool isLoading;
  final String label;
  final VoidCallback? onPressed;
  const PSLoadingButton({super.key, required this.isLoading, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox(width: 20, height: 20,
              child: CircularProgressIndicator(color: Color(0xFF2A1206), strokeWidth: 2))
          : Text(label),
    );
  }
}
