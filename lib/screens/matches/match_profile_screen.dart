import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../dates/plan_date_screen.dart';
import '../../services/signal_service.dart';
import '../../services/chat_service.dart';
import '../../services/purchase_service.dart';
import '../../services/moderation_service.dart';
import '../chat/chat_screen.dart';
import '../../models/spectrum_question.dart';
import '../../models/spectrum_service.dart';
import 'matches_screen.dart';
import 'compatibility_deep_dive.dart';

class MatchProfileScreen extends StatefulWidget {
  final MatchResult match;
  final Map<String, SpectrumAnswer> myAnswers;
  const MatchProfileScreen({super.key, required this.match, required this.myAnswers});
  @override
  State<MatchProfileScreen> createState() => _MatchProfileScreenState();
}

class _MatchProfileScreenState extends State<MatchProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  static const List<String> _categories = ['personality', 'social', 'values', 'relationships'];
  final Map<String, Color> _categoryColors = {
    'personality': const Color(0xFF7B5EA7), 'social': const Color(0xFF2E86AB),
    'values': const Color(0xFF44BBA4), 'relationships': PSColors.ember,
  };
  final Map<String, String> _categoryLabels = {
    'personality': 'Personality', 'social': 'Social habits',
    'values': 'Values', 'relationships': 'Relationships',
  };

  @override
  void initState() { super.initState(); _tabCtrl = TabController(length: _categories.length + 1, vsync: this); }
  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  String get _roomLabel { switch (widget.match.roomTier) { case 'study': return 'The Study'; case 'chaise': return 'The Chaise'; default: return 'The Parlor'; } }
  Color get _roomColor { switch (widget.match.roomTier) { case 'study': return const Color(0xFF44BBA4); case 'chaise': return const Color(0xFF7B5EA7); default: return PSColors.ember; } }
  int get _theirTierLevel { switch (widget.match.roomTier) { case 'study': return 1; case 'chaise': return 2; default: return 0; } }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.bgSurface,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(expandedHeight: 280, pinned: true, backgroundColor: PSColors.bgSurface,
            leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded, color: PSColors.textPrimary, size: 20), onPressed: () => Navigator.pop(context)),
            actions: [_moderationMenu()],
            flexibleSpace: FlexibleSpaceBar(background: widget.match.photoUrl != null
              ? Image.network(widget.match.photoUrl!, fit: BoxFit.cover, width: double.infinity,
                  errorBuilder: (_, __, ___) => Container(color: PSColors.bgCard, child: const Icon(Icons.person_rounded, color: PSColors.textMuted, size: 80)))
              : Container(color: PSColors.bgCard, child: const Icon(Icons.person_rounded, color: PSColors.textMuted, size: 80)))),
        ],
        body: Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.match.displayName, style: GoogleFonts.playfairDisplay(fontSize: 24, color: PSColors.textPrimary)),
                const SizedBox(height: 4),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(color: _roomColor.withOpacity(0.12), borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _roomColor.withOpacity(0.3))),
                  child: Text(_roomLabel, style: GoogleFonts.dmSans(fontSize: 11, color: _roomColor, fontWeight: FontWeight.w500))),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('${widget.match.overallScore.round()}%', style: GoogleFonts.playfairDisplay(fontSize: 32, color: PSColors.ember)),
                Text('overall match', style: GoogleFonts.dmSans(fontSize: 11, color: PSColors.textMuted)),
              ]),
            ])),
          TabBar(controller: _tabCtrl, isScrollable: true,
            labelColor: PSColors.ember, unselectedLabelColor: PSColors.textMuted,
            indicatorColor: PSColors.ember, indicatorSize: TabBarIndicatorSize.label,
            labelStyle: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w500),
            tabs: [const Tab(text: 'Overview'), ..._categories.map((c) => Tab(text: _categoryLabels[c]!))]),
          Expanded(child: TabBarView(controller: _tabCtrl, children: [
            // Overview
            ListView(padding: const EdgeInsets.all(16), children: [
              // Deep dive button
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => CompatibilityDeepDive(
                    matchName: widget.match.firstName,
                    overallScore: widget.match.overallScore,
                    categoryScores: widget.match.categoryScores,
                    myAnswers: widget.myAnswers,
                    theirAnswers: widget.match.theirAnswers,
                  ),
                )),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [PSColors.ember.withOpacity(0.15), PSColors.ember.withOpacity(0.05)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: PSColors.ember.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Text('💕', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('See why you match', style: GoogleFonts.playfairDisplay(fontSize: 16, color: PSColors.textPrimary)),
                            Text('Discover where you align and differ', style: GoogleFonts.dmSans(fontSize: 12, color: PSColors.textMuted)),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: PSColors.ember, size: 16),
                    ],
                  ),
                ),
              ),
              Text('Category breakdown', style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textMuted, letterSpacing: 0.5)),
              const SizedBox(height: 12),
              for (final category in _categories) Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(_categoryLabels[category]!, style: GoogleFonts.dmSans(fontSize: 14, color: PSColors.textPrimary))),
                    Text('${(widget.match.categoryScores[category] ?? 0).round()}%',
                      style: GoogleFonts.dmSans(fontSize: 14, color: _categoryColors[category]!, fontWeight: FontWeight.w600)),
                  ]),
                  const SizedBox(height: 6),
                  ClipRRect(borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(value: (widget.match.categoryScores[category] ?? 0) / 100,
                      backgroundColor: PSColors.bgCard, valueColor: AlwaysStoppedAnimation(_categoryColors[category]!), minHeight: 8)),
                ])),
            ]),
            // Category tabs
            ..._categories.map((category) {
              final questions = kTier1Questions.where((q) => q.category == category).toList();
              final needsUpgrade = _theirTierLevel > 0; // they have study/chaise answers
              return ListView(padding: const EdgeInsets.all(16), children: [
                if (needsUpgrade) ...[
                  Container(padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: const Color(0xFF7B5EA7).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF7B5EA7).withOpacity(0.3))),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('🛋️  ${widget.match.firstName} has answered questions from $_roomLabel',
                        style: GoogleFonts.dmSans(fontSize: 14, color: PSColors.textPrimary, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Text('Upgrade to $_roomLabel to see how well you match on their deeper questions.',
                        style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textSecondary, height: 1.5)),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: ElevatedButton(onPressed: () {},
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7B5EA7), padding: const EdgeInsets.symmetric(vertical: 10)),
                          child: Text('Upgrade to $_roomLabel', style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)))),
                        const SizedBox(width: 10),
                        Expanded(child: OutlinedButton(onPressed: () {},
                          style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF7B5EA7)), padding: const EdgeInsets.symmetric(vertical: 10)),
                          child: Text('Gift them entry', style: GoogleFonts.dmSans(fontSize: 13, color: const Color(0xFF7B5EA7))))),
                      ]),
                    ])),
                  const SizedBox(height: 16),
                ],
                for (final q in questions) ...[
                  Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: PSColors.bgCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: PSColors.borderSubtle)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      () {
                        final myA = widget.myAnswers[q.id];
                        final theirA = widget.match.theirAnswers[q.id];
                        final myVal = (myA != null && !myA.skipped) ? myA.value / 100.0 : null;
                        final theirVal = (theirA != null && !theirA.skipped) ? theirA.value / 100.0 : null;
                        double? compatScore;
                        if (myVal != null && theirVal != null) compatScore = (1.0 - (myVal - theirVal).abs()) * 100;
                        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(child: Text(q.question, style: GoogleFonts.playfairDisplay(fontSize: 14, color: PSColors.textPrimary))),
                            if (compatScore != null) Text('${compatScore.round()}%',
                              style: GoogleFonts.dmSans(fontSize: 13, color: _categoryColors[category]!, fontWeight: FontWeight.w600)),
                          ]),
                          const SizedBox(height: 10),
                          Row(children: [
                            Expanded(child: Text(q.leftLabel, style: GoogleFonts.dmSans(fontSize: 10, color: PSColors.textMuted, fontStyle: FontStyle.italic))),
                            Expanded(child: Text(q.rightLabel, textAlign: TextAlign.right, style: GoogleFonts.dmSans(fontSize: 10, color: PSColors.textMuted, fontStyle: FontStyle.italic))),
                          ]),
                          const SizedBox(height: 6),
                          if (myVal != null) _sliderRow('You', myVal, PSColors.ember),
                          const SizedBox(height: 4),
                          if (theirVal != null) _sliderRow('Them', theirVal, _categoryColors[category]!)
                          else Text('They skipped this one 🤔', style: GoogleFonts.dmSans(fontSize: 11, color: PSColors.textMuted, fontStyle: FontStyle.italic)),
                        ]);
                      }(),
                    ])),
                ],
              ]);
            }),
          ])),
        ]),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        decoration: const BoxDecoration(color: PSColors.bgElevated, border: Border(top: BorderSide(color: PSColors.borderSubtle))),
        child: Row(children: [
          _signalBtn('👁️', 'Glance', () => _sendSignal(PSSignalService.glance, 'Glance')),
          const SizedBox(width: 8),
          _signalBtn('🥂', 'Raise glass', () => _sendSignal(PSSignalService.raiseGlass, 'Raised glass')),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlanDateScreen(otherUid: widget.match.uid, otherName: widget.match.firstName))), child: const Text('📅 Plan'))),
          const SizedBox(width: 8),
          Expanded(child: ElevatedButton(onPressed: _sendNod, child: const Text('Send a nod →'))),
        ])),
    );
  }

  Widget _sliderRow(String label, double value, Color color) {
    return Row(children: [
      SizedBox(width: 36, child: Text(label, style: GoogleFonts.dmSans(fontSize: 10, color: PSColors.textMuted))),
      Expanded(child: LayoutBuilder(builder: (_, constraints) {
        final w = constraints.maxWidth;
        final thumbX = value * w;
        return SizedBox(height: 14, child: Stack(children: [
          Positioned(top: 6, left: 0, right: 0, child: Container(height: 3,
            decoration: BoxDecoration(color: PSColors.bgInput, borderRadius: BorderRadius.circular(2)))),
          Positioned(top: 6, left: 0, width: thumbX, child: Container(height: 3,
            decoration: BoxDecoration(color: color.withOpacity(0.5), borderRadius: BorderRadius.circular(2)))),
          Positioned(top: 2, left: (thumbX - 5).clamp(0.0, w - 10.0), child: Container(width: 10, height: 10,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color))),
        ]));
      })),
    ]);
  }

  Widget _moderationMenu() { return PopupMenuButton<String>(icon: const Icon(Icons.more_vert, color: PSColors.textPrimary), color: PSColors.bgElevated, onSelected: (v) { if (v == 'report') { _report(); } else if (v == 'block') { _block(); } }, itemBuilder: (_) => [PopupMenuItem(value: 'report', child: Text('Report', style: TextStyle(color: PSColors.textPrimary))), PopupMenuItem(value: 'block', child: Text('Block', style: TextStyle(color: PSColors.error)))]); }

  Future<void> _block() async { final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(backgroundColor: PSColors.bgSurface, title: Text('Block ' + widget.match.firstName + '?', style: TextStyle(color: PSColors.cream)), content: Text('They will not appear to you or be able to reach you. Undo anytime in Settings.', style: TextStyle(color: PSColors.textMuted)), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel', style: TextStyle(color: PSColors.textMuted))), TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Block', style: TextStyle(color: PSColors.error)))])); if (confirm != true) return; await PSModerationService.block(widget.match.uid, widget.match.firstName); if (!mounted) return; Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.match.firstName + ' blocked.'))); }

  Future<void> _report() async { final reason = await showModalBottomSheet<String>(context: context, backgroundColor: PSColors.bgElevated, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [Padding(padding: const EdgeInsets.all(16), child: Text('Report ' + widget.match.firstName, style: TextStyle(color: PSColors.textMuted))), ...PSModerationService.reportReasons.map((r) => ListTile(title: Text(r, style: TextStyle(color: PSColors.textPrimary)), onTap: () => Navigator.pop(context, r))), const SizedBox(height: 12)]))); if (reason == null) return; await PSModerationService.report(reportedUid: widget.match.uid, reason: reason, context: 'match_profile'); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thanks. Our team will review this.'))); }

  Future<void> _sendSignal(String type, String label) async { try { await PSSignalService.send(widget.match.uid, type); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(label + ' sent to ' + widget.match.firstName + '.'))); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not send. Try again.'))); } }

  Future<void> _sendNod() async { try { await PSSignalService.send(widget.match.uid, PSSignalService.nod); final mutual = await PSSignalService.isMutualNod(widget.match.uid); if (!mounted) return; if (mutual && PSPurchaseService.hasChaise) { final cid = await PSChatService.openConversation(widget.match.uid, widget.match.firstName); if (!mounted) return; Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(conversationId: cid, otherName: widget.match.firstName))); } else if (mutual) { showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: PSColors.bgSurface, title: Text('Mutual nod!', style: TextStyle(color: PSColors.cream)), content: Text('You both nodded. Unlock The Chaise to start the conversation.', style: TextStyle(color: PSColors.textMuted)), actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Later', style: TextStyle(color: PSColors.textMuted)))])); } else { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Nod sent to ' + widget.match.firstName + '. A chat opens if they nod back.'))); } } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not send your nod. Try again.'))); } }

  Widget _signalBtn(String icon, String label, VoidCallback onTap) {
    return GestureDetector(onTap: onTap,
      child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: PSColors.bgCard, borderRadius: BorderRadius.circular(10), border: Border.all(color: PSColors.borderSubtle)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(icon, style: const TextStyle(fontSize: 18)), const SizedBox(height: 2),
          Text(label, style: GoogleFonts.dmSans(fontSize: 10, color: PSColors.textMuted)),
        ])));
  }
}
