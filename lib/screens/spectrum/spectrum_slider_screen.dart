import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../models/spectrum_question.dart';
import '../../models/spectrum_service.dart';

class SpectrumSliderScreen extends StatefulWidget {
  final List<SpectrumQuestion> questions;
  final Map<String, SpectrumAnswer> existingAnswers;
  final int initialIndex;
  final void Function(SpectrumAnswer answer) onAnswered;
  final VoidCallback onAllDone;

  const SpectrumSliderScreen({
    super.key,
    required this.questions,
    required this.existingAnswers,
    required this.initialIndex,
    required this.onAnswered,
    required this.onAllDone,
  });

  @override
  State<SpectrumSliderScreen> createState() => _SpectrumSliderScreenState();
}

class _SpectrumSliderScreenState extends State<SpectrumSliderScreen>
    with SingleTickerProviderStateMixin {
  late int _currentIndex;
  double _value = 50;
  bool _hasInteracted = false;
  bool _isSaving = false;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  SpectrumQuestion get _current => widget.questions[_currentIndex];
  bool get _isLast => _currentIndex >= widget.questions.length - 1;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _loadCurrentAnswer();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  void _loadCurrentAnswer() {
    final existing = widget.existingAnswers[_current.id];
    if (existing != null && !existing.skipped) {
      _value = existing.value.toDouble();
      _hasInteracted = true;
    } else {
      _value = 50;
      _hasInteracted = false;
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final answer = SpectrumAnswer(
      questionId: _current.id,
      value: _value.round(),
      skipped: false,
      answeredAt: DateTime.now(),
    );
    await SpectrumService.saveAnswer(answer);
    widget.onAnswered(answer);
    setState(() => _isSaving = false);
    _advance();
  }

  Future<void> _skip() async {
    final answer = SpectrumAnswer(
      questionId: _current.id,
      value: 50,
      skipped: true,
      answeredAt: DateTime.now(),
    );
    await SpectrumService.saveAnswer(answer);
    widget.onAnswered(answer);
    _advance();
  }

  void _advance() {
    if (_isLast) {
      widget.onAllDone();
    } else {
      setState(() {
        _currentIndex++;
        _loadCurrentAnswer();
        if (!_pulseCtrl.isAnimating) _pulseCtrl.repeat(reverse: true);
      });
    }
  }

  Color get _thumbColor {
    if (_value <= 50) {
      return Color.lerp(const Color(0xFF2E86AB), PSColors.ember, _value / 50)!;
    } else {
      return Color.lerp(PSColors.ember, const Color(0xFF7B5EA7), (_value - 50) / 50)!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;
    return Scaffold(
      backgroundColor: PSColors.bgSurface,
      body: SafeArea(child: isLandscape ? _buildLandscape() : _buildRotatePrompt()),
    );
  }

  Widget _buildLandscape() {
    final progress = (_currentIndex + 1) / widget.questions.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
      child: Column(children: [
        Row(children: [
          GestureDetector(
            onTap: () {
              SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
              Navigator.of(context).pop();
            },
            child: const Icon(Icons.arrow_back_ios_rounded, color: PSColors.textMuted, size: 20)),
          const SizedBox(width: 12),
          Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: progress, backgroundColor: PSColors.bgCard,
              valueColor: const AlwaysStoppedAnimation(PSColors.ember), minHeight: 4))),
          const SizedBox(width: 12),
          Text('${_currentIndex + 1}/${widget.questions.length}',
            style: GoogleFonts.dmSans(fontSize: 12, color: PSColors.textMuted)),
          const SizedBox(width: 16),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(color: PSColors.bgCard, borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PSColors.borderSubtle)),
            child: Text(_current.category.toUpperCase(),
              style: GoogleFonts.dmSans(fontSize: 9, letterSpacing: 1.2, color: PSColors.textMuted, fontWeight: FontWeight.w600))),
          const SizedBox(width: 12),
          GestureDetector(onTap: _skip,
            child: Text('Skip', style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textMuted,
              decoration: TextDecoration.underline, decorationColor: PSColors.textMuted))),
        ]),
        const Spacer(),
        Text(_current.question, textAlign: TextAlign.center,
          style: GoogleFonts.playfairDisplay(fontSize: 24, color: PSColors.textPrimary, height: 1.3)),
        const SizedBox(height: 24),
        Row(children: [
          Expanded(child: Text(_current.leftLabel, style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textSecondary, fontStyle: FontStyle.italic))),
          Expanded(child: Text(_current.rightLabel, textAlign: TextAlign.right, style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textSecondary, fontStyle: FontStyle.italic))),
        ]),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 10,
            thumbShape: _PSThumbShape(color: _thumbColor, hasInteracted: _hasInteracted),
            activeTrackColor: _thumbColor.withOpacity(0.7),
            inactiveTrackColor: PSColors.bgCard,
            overlayColor: _thumbColor.withOpacity(0.15),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 36),
          ),
          child: Slider(
            value: _value, min: 0, max: 100,
            onChanged: (v) => setState(() {
              _value = v;
              _hasInteracted = true;
              if (_pulseCtrl.isAnimating) _pulseCtrl.stop();
            }),
          ),
        ),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (!_hasInteracted)
            AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, child) => Transform.scale(scale: _pulseAnim.value, child: child),
              child: Text('← slide to answer →',
                style: GoogleFonts.dmSans(fontSize: 12, color: PSColors.textMuted, letterSpacing: 0.5)))
          else
            SizedBox(width: 200,
              child: ElevatedButton(
                onPressed: !_isSaving ? _save : null,
                child: _isSaving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Color(0xFF2A1206), strokeWidth: 2))
                    : Text(_isLast ? 'Finish' : 'Next question'))),
        ]),
        const Spacer(),
      ]),
    );
  }

  Widget _buildRotatePrompt() {
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.screen_rotation_rounded, color: PSColors.ember, size: 48),
      const SizedBox(height: 16),
      Text('Rotate your phone sideways', style: GoogleFonts.playfairDisplay(fontSize: 20, color: PSColors.textPrimary)),
      const SizedBox(height: 8),
      Text('for the full slider experience', style: GoogleFonts.dmSans(fontSize: 14, color: PSColors.textMuted)),
    ]));
  }
}

class _PSThumbShape extends SliderComponentShape {
  final Color color;
  final bool hasInteracted;
  const _PSThumbShape({required this.color, required this.hasInteracted});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(44, 44);

  @override
  void paint(PaintingContext context, Offset center,
      {required Animation<double> activationAnimation, required Animation<double> enableAnimation,
      required bool isDiscrete, required TextPainter labelPainter, required RenderBox parentBox,
      required SliderThemeData sliderTheme, required TextDirection textDirection,
      required double value, required double textScaleFactor, required Size sizeWithOverflow}) {
    final canvas = context.canvas;
    canvas.drawCircle(center, 22, Paint()..color = color..style = PaintingStyle.fill);
    canvas.drawCircle(center, 10, Paint()..color = const Color(0xFF130D08)..style = PaintingStyle.fill);
    if (!hasInteracted) {
      canvas.drawCircle(center, 28, Paint()..color = color.withOpacity(0.3)..style = PaintingStyle.stroke..strokeWidth = 2);
    }
  }
}
