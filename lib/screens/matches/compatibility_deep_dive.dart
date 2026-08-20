import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../models/spectrum_question.dart';

class CompatibilityDeepDive extends StatelessWidget {
  final String matchName;
  final double overallScore;
  final Map<String, double> categoryScores;
  final Map<String, SpectrumAnswer> myAnswers;
  final Map<String, SpectrumAnswer> theirAnswers;

  const CompatibilityDeepDive({
    super.key,
    required this.matchName,
    required this.overallScore,
    required this.categoryScores,
    required this.myAnswers,
    required this.theirAnswers,
  });

  static const _categoryIcons = {
    'personality': '🧠',
    'social': '🌿',
    'values': '🏛️',
    'relationships': '🕯️',
  };

  static const _categoryColors = {
    'personality': Color(0xFFB39DDB),
    'social': Color(0xFF4FC3F7),
    'values': Color(0xFF80CBC4),
    'relationships': Color(0xFFFFAB76),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.bgSurface,
      appBar: AppBar(
        backgroundColor: PSColors.bgSurface,
        elevation: 0,
        title: Text('You & $matchName', style: GoogleFonts.playfairDisplay(color: PSColors.textPrimary, fontSize: 20)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: PSColors.textMuted),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overall score with ring
            Center(
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 160,
                        height: 160,
                        child: CircularProgressIndicator(
                          value: overallScore / 100,
                          strokeWidth: 8,
                          backgroundColor: PSColors.borderSubtle,
                          valueColor: const AlwaysStoppedAnimation(PSColors.ember),
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            '${overallScore.round()}%',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 48,
                              fontWeight: FontWeight.w700,
                              color: PSColors.ember,
                            ),
                          ),
                          Text('match', style: GoogleFonts.dmSans(color: PSColors.textMuted, fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Overall Compatibility', style: GoogleFonts.dmSans(color: PSColors.textSecondary, fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Category breakdown
            Text('Category Breakdown', style: GoogleFonts.playfairDisplay(color: PSColors.textPrimary, fontSize: 20)),
            const SizedBox(height: 16),
            ...categoryScores.entries.map((e) => _buildCategoryBar(e.key, e.value)),
            
            const SizedBox(height: 32),

            // Shared answers highlight
            Row(
              children: [
                const Text('💕', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text('Where You Align', style: GoogleFonts.playfairDisplay(color: PSColors.textPrimary, fontSize: 20)),
              ],
            ),
            const SizedBox(height: 16),
            if (_getSharedAnswers().isEmpty)
              Text('Answer more questions to see where you align!', style: GoogleFonts.dmSans(color: PSColors.textMuted))
            else
              ..._getSharedAnswers().map((q) => _buildSharedAnswer(q)),

            const SizedBox(height: 32),

            // Different perspectives
            Row(
              children: [
                const Text('💬', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text('Different Perspectives', style: GoogleFonts.playfairDisplay(color: PSColors.textPrimary, fontSize: 20)),
              ],
            ),
            const SizedBox(height: 8),
            Text('Differences can spark great conversations!', style: GoogleFonts.dmSans(color: PSColors.textMuted, fontSize: 14)),
            const SizedBox(height: 16),
            if (_getDifferentAnswers().isEmpty)
              Text('You two are very aligned!', style: GoogleFonts.dmSans(color: PSColors.textMuted))
            else
              ..._getDifferentAnswers().take(3).map((q) => _buildDifferentAnswer(q)),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBar(String category, double score) {
    final displayName = {
      'personality': 'Personality',
      'social': 'Social Style',
      'values': 'Values',
      'relationships': 'Relationships',
    }[category] ?? category;
    final icon = _categoryIcons[category] ?? '•';
    final color = _categoryColors[category] ?? PSColors.ember;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PSColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PSColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(icon, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Text(displayName, style: GoogleFonts.dmSans(color: PSColors.textPrimary, fontWeight: FontWeight.w500)),
                ],
              ),
              Text('${score.round()}%', style: GoogleFonts.playfairDisplay(color: color, fontSize: 22, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: score / 100,
              backgroundColor: PSColors.bgInput,
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  List<SpectrumQuestion> _getSharedAnswers() {
    return kTier1Questions.where((q) {
      final myVal = myAnswers[q.id]?.value;
      final theirVal = theirAnswers[q.id]?.value;
      if (myVal == null || theirVal == null) return false;
      return (myVal - theirVal).abs() <= 15;
    }).take(3).toList();
  }

  List<SpectrumQuestion> _getDifferentAnswers() {
    return kTier1Questions.where((q) {
      final myVal = myAnswers[q.id]?.value;
      final theirVal = theirAnswers[q.id]?.value;
      if (myVal == null || theirVal == null) return false;
      return (myVal - theirVal).abs() > 40;
    }).toList();
  }

  Widget _buildSharedAnswer(SpectrumQuestion q) {
    final myVal = myAnswers[q.id]?.value ?? 50;
    final position = myVal > 66 ? q.rightLabel : (myVal < 33 ? q.leftLabel : 'Balanced');
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PSColors.ember.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PSColors.ember.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q.question, style: GoogleFonts.dmSans(color: PSColors.textPrimary, height: 1.4)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.favorite, color: PSColors.ember, size: 16),
              const SizedBox(width: 6),
              Text('Both lean "$position"', style: GoogleFonts.dmSans(color: PSColors.ember, fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDifferentAnswer(SpectrumQuestion q) {
    final myVal = myAnswers[q.id]?.value ?? 50;
    final theirVal = theirAnswers[q.id]?.value ?? 50;
    final myPosition = myVal > 66 ? q.rightLabel : (myVal < 33 ? q.leftLabel : 'Balanced');
    final theirPosition = theirVal > 66 ? q.rightLabel : (theirVal < 33 ? q.leftLabel : 'Balanced');
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PSColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PSColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q.question, style: GoogleFonts.dmSans(color: PSColors.textPrimary, height: 1.4)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(
                    color: PSColors.ember.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text('You', style: GoogleFonts.dmSans(color: PSColors.textMuted, fontSize: 11)),
                      const SizedBox(height: 2),
                      Text(myPosition, style: GoogleFonts.dmSans(color: PSColors.ember, fontSize: 13, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.compare_arrows, color: PSColors.textMuted, size: 20),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(
                    color: PSColors.bgInput,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(matchName, style: GoogleFonts.dmSans(color: PSColors.textMuted, fontSize: 11)),
                      const SizedBox(height: 2),
                      Text(theirPosition, style: GoogleFonts.dmSans(color: PSColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
