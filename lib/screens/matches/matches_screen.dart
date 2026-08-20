import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../shop/parlor_shop_screen.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../../widgets/verified_badge.dart';
import '../../models/spectrum_question.dart';
import '../../models/spectrum_service.dart';
import 'match_profile_screen.dart';

class MatchResult {
  final String uid;
  final String firstName;
  final String? lastName;
  final String? photoUrl;
  final String roomTier;
  final double overallScore;
  final Map<String, double> categoryScores;
  final Map<String, SpectrumAnswer> theirAnswers;
  final bool isVerified;
  const MatchResult({required this.uid, required this.firstName, this.lastName, this.photoUrl, required this.roomTier, required this.overallScore, required this.categoryScores, required this.theirAnswers, this.isVerified = false});
  String get displayName => '$firstName${lastName != null ? ' ${lastName![0]}.' : ''}';
}

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});
  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  bool _loading = true;
  String? _error;
  Map<String, SpectrumAnswer> _myAnswers = {};
  List<MatchResult> _allMatches = [];
  Set<String> _favorites = {};

  final Map<String, Color> _categoryColors = {
    'personality': const Color(0xFFB39DDB),
    'social': const Color(0xFF4FC3F7),
    'values': const Color(0xFF80CBC4),
    'relationships': const Color(0xFFFFAB76),
  };
  final Map<String, String> _categoryLabels = {
    'personality': 'Personality', 'social': 'Social habits',
    'values': 'Values', 'relationships': 'Relationships',
  };
  final Map<String, String> _categoryIcons = {
    'personality': '🧠', 'social': '🌿', 'values': '🏛️', 'relationships': '🕯️',
  };

  @override
  void initState() { super.initState(); _loadMatches(); }

  Future<void> _loadFavorites() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final favs = List<String>.from(doc.data()?['favorites'] ?? []);
    if (mounted) setState(() => _favorites = favs.toSet());
  }

  Future<void> _toggleFavorite(String uid) async {
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    if (myUid == null) return;
    setState(() {
      if (_favorites.contains(uid)) { _favorites.remove(uid); }
      else { _favorites.add(uid); }
    });
    await FirebaseFirestore.instance.collection('users').doc(myUid)
        .update({'favorites': _favorites.toList()});
  }

  Future<void> _loadMatches() async {
    setState(() { _loading = true; _error = null; });
    try {
      final myUid = FirebaseAuth.instance.currentUser!.uid;
      _myAnswers = await SpectrumService.loadMyAnswers();
      if (_myAnswers.isEmpty) { setState(() => _loading = false); return; }
      final usersSnap = await FirebaseFirestore.instance
          .collection('users').where('questionsAnswered', isGreaterThan: 0).limit(100).get();
      final matches = <MatchResult>[];
      for (final userDoc in usersSnap.docs) {
        if (userDoc.id == myUid) continue;
        final data = userDoc.data();
        final theirAnswers = await SpectrumService.loadUserAnswers(userDoc.id);
        if (theirAnswers.isEmpty) continue;
        final overallScore = SpectrumService.calculateCompatibility(_myAnswers, theirAnswers);
        if (overallScore < 1) continue;
        final categoryScores = <String, double>{};
        for (final category in ['personality', 'social', 'values', 'relationships']) {
          final catIds = kTier1Questions.where((q) => q.category == category).map((q) => q.id).toSet();
          final myFiltered = Map.fromEntries(_myAnswers.entries.where((e) => catIds.contains(e.key)));
          final theirFiltered = Map.fromEntries(theirAnswers.entries.where((e) => catIds.contains(e.key)));
          categoryScores[category] = SpectrumService.calculateCompatibility(myFiltered, theirFiltered);
        }
        matches.add(MatchResult(uid: userDoc.id, firstName: data['firstName'] ?? 'Unknown',
          lastName: data['lastName'], photoUrl: data['mainPhoto'],
          roomTier: data['roomTier'] ?? 'parlor', overallScore: overallScore,
          categoryScores: categoryScores, theirAnswers: theirAnswers,
          isVerified: data['isVerified'] == true));
      }
      matches.sort((a, b) => b.overallScore.compareTo(a.overallScore));
      setState(() { _allMatches = matches; _loading = false; });
    } catch (e) { setState(() { _error = e.toString(); _loading = false; }); }
  }

  List<MatchResult> _topForCategory(String category, {int limit = 3}) {
    final sorted = List<MatchResult>.from(_allMatches)
      ..sort((a, b) => (b.categoryScores[category] ?? 0).compareTo(a.categoryScores[category] ?? 0));
    return sorted.take(limit).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: PSColors.bgSurface, elevation: 0,
        title: Text('Your matches', style: GoogleFonts.playfairDisplay(
          color: PSColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w400)),
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded, color: PSColors.textMuted, size: 22), onPressed: _loadMatches)],
      ),
      body: _loading ? const Center(child: CircularProgressIndicator(color: PSColors.ember))
          : _error != null ? _ErrorView(error: _error!, onRetry: _loadMatches)
          : _myAnswers.isEmpty ? _EmptyAnswersView()
          : _allMatches.isEmpty ? _EmptyMatchesView()
          : ListView(padding: const EdgeInsets.only(bottom: 32), children: [
              _SectionHeader(icon: '✨', title: 'Your top overall matches', subtitle: '${_allMatches.length} people found', color: PSColors.ember),
              for (int i = 0; i < _allMatches.take(5).length; i++)
                _MatchCard(match: _allMatches[i], rank: i + 1, isFavorite: _favorites.contains(_allMatches[i].uid), onFavorite: () => _toggleFavorite(_allMatches[i].uid), scoreLabel: 'Overall',
                  score: _allMatches[i].overallScore, accentColor: PSColors.ember, myAnswers: _myAnswers),
              const SizedBox(height: 8),
              const Divider(color: PSColors.borderSubtle, indent: 16, endIndent: 16),
              for (final category in ['personality', 'social', 'values', 'relationships']) ...[
                _SectionHeader(icon: _categoryIcons[category]!, title: 'Top ${_categoryLabels[category]!.toLowerCase()} matches', subtitle: null, color: _categoryColors[category]!),
                for (final match in _topForCategory(category, limit: 3))
                  _MatchCard(match: match, rank: null, isFavorite: _favorites.contains(match.uid), onFavorite: () => _toggleFavorite(match.uid), scoreLabel: _categoryLabels[category]!,
                    score: match.categoryScores[category] ?? 0, accentColor: _categoryColors[category]!, myAnswers: _myAnswers),
                const SizedBox(height: 8),
              ],
            ]),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String icon; final String title; final String? subtitle; final Color color;
  const _SectionHeader({required this.icon, required this.title, required this.subtitle, required this.color});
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

class _MatchCard extends StatelessWidget {
  final MatchResult match; final int? rank; final String scoreLabel;
  final double score; final Color accentColor; final Map<String, SpectrumAnswer> myAnswers;
  final bool isFavorite;
  final VoidCallback? onFavorite;
  const _MatchCard({required this.match, required this.rank,
    this.isFavorite = false, this.onFavorite, required this.scoreLabel, required this.score, required this.accentColor, required this.myAnswers});

  String get _roomLabel { switch (match.roomTier) { case 'study': return 'The Study'; case 'chaise': return 'The Chaise'; default: return 'The Parlor'; } }
  Color get _roomColor { switch (match.roomTier) { case 'study': return const Color(0xFF44BBA4); case 'chaise': return const Color(0xFF7B5EA7); default: return PSColors.ember; } }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MatchProfileScreen(match: match, myAnswers: myAnswers))),
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: PSColors.bgCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: PSColors.borderSubtle)),
      child: Row(children: [
        if (rank != null) Container(width: 28, height: 28, margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(shape: BoxShape.circle, color: rank! <= 3 ? accentColor.withOpacity(0.15) : PSColors.bgInput,
            border: Border.all(color: rank! <= 3 ? accentColor.withOpacity(0.4) : PSColors.borderSubtle)),
          child: Center(child: Text('$rank', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: rank! <= 3 ? accentColor : PSColors.textMuted)))),
        Stack(
          children: [
            Container(width: 52, height: 52, decoration: const BoxDecoration(shape: BoxShape.circle, color: PSColors.bgInput),
              child: ClipOval(child: match.photoUrl != null ? Image.network(match.photoUrl!, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.person_rounded, color: PSColors.textMuted, size: 28))
                : const Icon(Icons.person_rounded, color: PSColors.textMuted, size: 28))),
            if (match.isVerified)
              Positioned(bottom: 0, right: 0, child: VerifiedBadge(size: 16)),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(match.displayName, style: GoogleFonts.playfairDisplay(fontSize: 16, color: PSColors.textPrimary)),
            if (match.isVerified) ...[const SizedBox(width: 4), const VerifiedBadge(size: 14)],
          ]),
          const SizedBox(height: 2),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: _roomColor.withOpacity(0.12), borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _roomColor.withOpacity(0.3))),
            child: Text(_roomLabel, style: GoogleFonts.dmSans(fontSize: 10, color: _roomColor, fontWeight: FontWeight.w500))),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${score.round()}%', style: GoogleFonts.playfairDisplay(fontSize: 22, color: accentColor)),
          Text(scoreLabel, style: GoogleFonts.dmSans(fontSize: 10, color: PSColors.textMuted)),
        ]),
      ]),
    ));
}

class _EmptyAnswersView extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(32),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('🕯️', style: TextStyle(fontSize: 56)), const SizedBox(height: 20),
      Text('Answer some questions first', textAlign: TextAlign.center,
        style: GoogleFonts.playfairDisplay(fontSize: 22, color: PSColors.textPrimary)),
      const SizedBox(height: 10),
      Text('Head to Your Spectrum and answer at least a few questions to start seeing matches.',
        textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 14, color: PSColors.textSecondary, height: 1.6)),
    ])));
}

class _EmptyMatchesView extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(32),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('🚪', style: TextStyle(fontSize: 56)), const SizedBox(height: 20),
      Text('The parlor is quiet', textAlign: TextAlign.center,
        style: GoogleFonts.playfairDisplay(fontSize: 22, color: PSColors.textPrimary)),
      const SizedBox(height: 10),
      Text('No matches yet — check back soon as more people answer their spectrum questions.',
        textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 14, color: PSColors.textSecondary, height: 1.6)),
    ])));
}

class _ErrorView extends StatelessWidget {
  final String error; final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(32),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.error_outline_rounded, color: PSColors.error, size: 48), const SizedBox(height: 16),
      Text('Something went wrong', style: GoogleFonts.playfairDisplay(fontSize: 20, color: PSColors.textPrimary)),
      const SizedBox(height: 8),
      Text(error, style: GoogleFonts.dmSans(fontSize: 12, color: PSColors.textMuted), textAlign: TextAlign.center),
      const SizedBox(height: 20),
      OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
    ])));
}
