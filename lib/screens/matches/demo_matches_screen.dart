import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../models/spectrum_question.dart';
import 'matches_screen.dart';
import 'match_profile_screen.dart';
import '../../widgets/verified_badge.dart';
import '../../services/demo_service.dart';

class DemoMatchesScreen extends StatelessWidget {
  final List<MatchResult> matches;
  final Map<String, SpectrumAnswer> myAnswers;

  const DemoMatchesScreen({super.key, required this.matches, required this.myAnswers});

  final Map<String, Color> _categoryColors = const {
    'personality': Color(0xFFB39DDB), 'social': Color(0xFF4FC3F7),
    'values': Color(0xFF80CBC4), 'relationships': Color(0xFFFFAB76),
  };
  final Map<String, String> _categoryLabels = const {
    'personality': 'Personality', 'social': 'Social habits',
    'values': 'Values', 'relationships': 'Relationships',
  };
  final Map<String, String> _categoryIcons = const {
    'personality': '🧠', 'social': '🌿', 'values': '🏛️', 'relationships': '🕯️',
  };

  List<MatchResult> _topForCategory(String category) {
    final sorted = List<MatchResult>.from(matches)
      ..sort((a, b) => (b.categoryScores[category] ?? 0).compareTo(a.categoryScores[category] ?? 0));
    return sorted.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: PSColors.bgSurface, elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: PSColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context)),
        title: Text('Demo — Your matches', style: GoogleFonts.playfairDisplay(
          color: PSColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w400)),
      ),
      body: Column(children: [
        // Demo banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: PSColors.ember.withOpacity(0.1),
          child: Row(children: [
            const Text('✨', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Expanded(child: Text('This is a demo with sample profiles. Create an account to find your real matches.',
              style: GoogleFonts.dmSans(fontSize: 12, color: PSColors.ember, height: 1.4))),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Text('Sign up', style: GoogleFonts.dmSans(
                fontSize: 12, color: PSColors.ember, fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline, decorationColor: PSColors.ember))),
          ])),

        Expanded(child: ListView(padding: const EdgeInsets.only(bottom: 32), children: [
          _SectionHeaderD(icon: '✨', title: 'Your top overall matches', subtitle: '${matches.length} sample profiles', color: PSColors.ember),
          for (int i = 0; i < matches.take(5).length; i++)
            _MatchCardD(match: matches[i], rank: i + 1, scoreLabel: 'Overall',
              score: matches[i].overallScore, accentColor: PSColors.ember,
              myAnswers: myAnswers),
          const SizedBox(height: 8),
          const Divider(color: PSColors.borderSubtle, indent: 16, endIndent: 16),
          for (final category in ['personality', 'social', 'values', 'relationships']) ...[
            _SectionHeaderD(icon: _categoryIcons[category]!, title: 'Top ${_categoryLabels[category]!.toLowerCase()} matches',
              subtitle: null, color: _categoryColors[category]!),
            for (final match in _topForCategory(category))
              _MatchCardD(match: match, rank: null, scoreLabel: _categoryLabels[category]!,
                score: match.categoryScores[category] ?? 0,
                accentColor: _categoryColors[category]!, myAnswers: myAnswers),
            const SizedBox(height: 8),
          ],
        ])),
      ]),
    );
  }
}

class _SectionHeaderD extends StatelessWidget {
  final String icon; final String title; final String? subtitle; final Color color;
  const _SectionHeaderD({required this.icon, required this.title, required this.subtitle, required this.color});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
    child: Row(children: [
      Text(icon, style: const TextStyle(fontSize: 18)), const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: GoogleFonts.playfairDisplay(fontSize: 17, color: PSColors.textPrimary)),
        if (subtitle != null) Text(subtitle!, style: GoogleFonts.dmSans(fontSize: 12, color: PSColors.textMuted)),
      ])),
    ]));
}

class _MatchCardD extends StatelessWidget {
  final MatchResult match; final int? rank; final String scoreLabel;
  final double score; final Color accentColor; final Map<String, SpectrumAnswer> myAnswers;
  const _MatchCardD({required this.match, required this.rank, required this.scoreLabel,
    required this.score, required this.accentColor, required this.myAnswers});

  String get _roomLabel { switch (match.roomTier) { case 'study': return 'The Study'; case 'chaise': return 'The Chaise'; default: return 'The Parlor'; } }
  Color get _roomColor { switch (match.roomTier) { case 'study': return const Color(0xFF44BBA4); case 'chaise': return const Color(0xFF7B5EA7); default: return PSColors.ember; } }

  @override
  Widget build(BuildContext context) {
    final videoPrompt = DemoService.videoPromptFor(match.uid);
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => MatchProfileScreen(match: match, myAnswers: myAnswers))),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: PSColors.bgCard, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: PSColors.borderSubtle)),
        child: Row(children: [
          if (rank != null) Container(width: 28, height: 28, margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(shape: BoxShape.circle,
              color: rank! <= 3 ? accentColor.withOpacity(0.15) : PSColors.bgInput,
              border: Border.all(color: rank! <= 3 ? accentColor.withOpacity(0.4) : PSColors.borderSubtle)),
            child: Center(child: Text('$rank', style: GoogleFonts.dmSans(fontSize: 12,
              fontWeight: FontWeight.w600, color: rank! <= 3 ? accentColor : PSColors.textMuted)))),
          ClipRRect(borderRadius: BorderRadius.circular(26),
            child: SizedBox(width: 52, height: 52,
              child: (match.photoUrl != null && match.photoUrl!.isNotEmpty)
                ? Image.network(match.photoUrl!, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: PSColors.bgInput,
                      child: const Center(child: Icon(Icons.person_rounded, color: PSColors.textMuted, size: 28))))
                : Container(color: PSColors.bgInput,
                    child: const Center(child: Icon(Icons.person_rounded, color: PSColors.textMuted, size: 28))))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(match.displayName, style: GoogleFonts.playfairDisplay(fontSize: 18, color: PSColors.textPrimary))),
              if (match.isVerified) ...[const SizedBox(width: 6), const VerifiedBadge(size: 14)],
            ]),
            const SizedBox(height: 2),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: _roomColor.withOpacity(0.12), borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _roomColor.withOpacity(0.3))),
              child: Text(_roomLabel, style: GoogleFonts.dmSans(fontSize: 10, color: _roomColor, fontWeight: FontWeight.w500))),
            if (videoPrompt != null) Padding(padding: const EdgeInsets.only(top: 5),
              child: Row(children: [
                const Text('🎥', style: TextStyle(fontSize: 11)), const SizedBox(width: 4),
                Expanded(child: Text('"$videoPrompt"', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(fontSize: 11, fontStyle: FontStyle.italic, color: PSColors.textSecondary))),
              ])),
          ])),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${score.round()}%', style: GoogleFonts.playfairDisplay(fontSize: 26, color: accentColor)),
            Text(scoreLabel, style: GoogleFonts.dmSans(fontSize: 12, color: PSColors.textSecondary)),
          ]),
        ])));
  }
}
