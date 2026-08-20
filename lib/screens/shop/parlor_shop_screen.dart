import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../services/purchase_service.dart';

class ParlorShopScreen extends StatefulWidget {
  const ParlorShopScreen({super.key});
  @override
  State<ParlorShopScreen> createState() => _ParlorShopScreenState();
}

class _ParlorShopScreenState extends State<ParlorShopScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() { super.initState(); _tabs = TabController(length: 2, vsync: this); }
  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  Future<void> _buy(String productId) async {
    await PSPurchaseService.purchase(productId);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.bgSurface,
      appBar: AppBar(
        backgroundColor: PSColors.bgSurface, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded, color: PSColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context)),
        title: Text('The Parlor Shop', style: GoogleFonts.playfairDisplay(
          color: PSColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w400)),
        bottom: TabBar(
          controller: _tabs,
          labelColor: PSColors.ember,
          unselectedLabelColor: PSColors.textMuted,
          indicatorColor: PSColors.ember,
          labelStyle: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600),
          tabs: const [Tab(text: 'Signals'), Tab(text: 'Rooms')]),
      ),
      body: TabBarView(controller: _tabs, children: [
        _SignalsTab(onBuy: _buy),
        _RoomsTab(onBuy: _buy),
      ]),
    );
  }
}

class _SignalsTab extends StatelessWidget {
  final Future<void> Function(String) onBuy;
  const _SignalsTab({required this.onBuy});

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _ExplainerCard(
        icon: '✨',
        title: 'How signals work',
        body: 'Signals are how you express interest — anonymously or openly. Each signal reveals a little more of who you are. A mutual Nod unlocks conversation in The Chaise.',
      ),
      const SizedBox(height: 8),
      _SignalCard(
        icon: '👁️', name: 'A Glance', price: PSPurchaseService.priceFor('com.parlorslide.app.glance', '\$0.99'),
        description: 'Let someone know you noticed them — anonymously. They will see: Someone glanced at you.',
        productId: 'com.parlorslide.app.glance', onBuy: onBuy, balance: PSPurchaseService.glances),
      _SignalCard(
        icon: '🥂', name: 'A Raised Glass', price: PSPurchaseService.priceFor('com.parlorslide.app.raisedglass', '\$1.99'),
        description: 'A warm acknowledgment. They see your first name only.',
        productId: 'com.parlorslide.app.raisedglass', onBuy: onBuy, balance: PSPurchaseService.raisedGlasses),
      _SignalCard(
        icon: '💌', name: 'A Nod', price: PSPurchaseService.priceFor('com.parlorslide.app.nod', '\$2.99'),
        description: 'A direct expression of interest. They see your full name. A mutual Nod unlocks conversation.',
        productId: 'com.parlorslide.app.nod', onBuy: onBuy, balance: PSPurchaseService.nods),
      _SignalCard(
        icon: '🚪', name: 'Room Entry Gift', price: PSPurchaseService.priceFor('com.parlorslide.app.roomentrygift', '\$4.99'),
        description: 'Invite someone into your next room — anonymously or with your name. They choose to accept.',
        productId: 'com.parlorslide.app.roomentrygift', onBuy: onBuy, balance: PSPurchaseService.roomGifts),
      const SizedBox(height: 16),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text('Bundles', style: GoogleFonts.playfairDisplay(fontSize: 18, color: PSColors.textPrimary))),
      const SizedBox(height: 8),
      _BundleCard(
        icon: '🕯️', name: 'Parlor Starter', price: PSPurchaseService.priceFor('com.parlorslide.app.bundle.starter', '\$3.99'),
        description: '3 Glances + 2 Raised Glasses. A gentle way to begin.', 
        productId: 'com.parlorslide.app.bundle.starter', onBuy: onBuy),
      _BundleCard(
        icon: '💌', name: 'Social Season', price: PSPurchaseService.priceFor('com.parlorslide.app.bundle.nods', '\$9.99'),
        description: '5 Nods. Make your interest known across the room.',
        productId: 'com.parlorslide.app.bundle.nods', onBuy: onBuy),
      _BundleCard(
        icon: '🚪', name: "Host's Privilege", price: PSPurchaseService.priceFor('com.parlorslide.app.bundle.host', '\$9.99'),
        description: '3 Room Entry Gifts. Open doors for the connections worth pursuing.',
        productId: 'com.parlorslide.app.bundle.host', onBuy: onBuy),
      const SizedBox(height: 32),
    ]);
  }
}

class _RoomsTab extends StatelessWidget {
  final Future<void> Function(String) onBuy;
  const _RoomsTab({required this.onBuy});

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      _ExplainerCard(
        icon: '🏛️',
        title: 'The room system',
        body: 'Each room unlocks deeper questions and new ways to connect. Complete all questions in your current room before moving to the next. The further in you go, the more you reveal — and the better your matches.',
      ),
      const SizedBox(height: 8),
      _RoomCard(
        icon: '🕯️', name: 'The Parlor', price: 'Free',
        description: '20 questions covering personality, social habits, values, and relationships. Everyone starts here.',
        features: ['20 spectrum questions', 'Compatibility scores', 'Browse matches', 'Send signals'],
        unlocked: true, current: PSPurchaseService.userTier == 'parlor',
        productId: null, onBuy: onBuy),
      _RoomCard(
        icon: '📖', name: 'The Study', price: PSPurchaseService.priceFor('com.parlorslide.app.study.monthly', '\$4.99/mo'),
        description: '20 deeper questions on money, family, politics, religion, conflict, and ambition.',
        features: ['20 deeper questions', 'Richer compatibility', 'Better match precision', 'Study-level photos'],
        unlocked: PSPurchaseService.hasStudy, current: PSPurchaseService.userTier == 'study',
        productId: 'com.parlorslide.app.study.monthly', onBuy: onBuy),
      _RoomCard(
        icon: '🛋️', name: 'The Chaise', price: PSPurchaseService.priceFor('com.parlorslide.app.chaise.monthly', '\$9.99/mo'),
        description: '15 intimate questions on vulnerability, attachment, and what love means to you. Mutual Nods unlock conversation.',
        features: ['15 intimate questions', 'Deepest compatibility', 'Chaise-level photos', '💬 Chat unlocked'],
        unlocked: PSPurchaseService.hasChaise, current: PSPurchaseService.userTier == 'chaise',
        productId: 'com.parlorslide.app.chaise.monthly', onBuy: onBuy),
      const SizedBox(height: 32),
    ]);
  }
}

class _ExplainerCard extends StatelessWidget {
  final String icon, title, body;
  const _ExplainerCard({required this.icon, required this.title, required this.body});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: PSColors.ember.withOpacity(0.08),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: PSColors.ember.withOpacity(0.2))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 8),
        Text(title, style: GoogleFonts.playfairDisplay(fontSize: 16, color: PSColors.textPrimary)),
      ]),
      const SizedBox(height: 8),
      Text(body, style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textSecondary, height: 1.6)),
    ]));
}

class _SignalCard extends StatefulWidget {
  final String icon, name, price, description, productId;
  final int balance;
  final Future<void> Function(String) onBuy;
  const _SignalCard({required this.icon, required this.name, required this.price,
    required this.description, required this.productId, required this.onBuy, required this.balance});
  @override
  State<_SignalCard> createState() => _SignalCardState();
}

class _SignalCardState extends State<_SignalCard> {
  bool _loading = false;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: PSColors.bgCard, borderRadius: BorderRadius.circular(14),
      border: Border.all(color: PSColors.borderSubtle)),
    child: Row(children: [
      Text(widget.icon, style: const TextStyle(fontSize: 28)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(widget.name, style: GoogleFonts.playfairDisplay(fontSize: 15, color: PSColors.textPrimary)),
          const Spacer(),
          if (widget.balance > 0)
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: PSColors.ember.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
              child: Text('${widget.balance} left', style: GoogleFonts.dmSans(fontSize: 11, color: PSColors.ember))),
        ]),
        const SizedBox(height: 4),
        Text(widget.description, style: GoogleFonts.dmSans(fontSize: 12, color: PSColors.textSecondary, height: 1.5)),
        const SizedBox(height: 8),
        SizedBox(width: 120, child: ElevatedButton(
          onPressed: _loading ? null : () async {
            setState(() => _loading = true);
            await widget.onBuy(widget.productId);
            if (mounted) setState(() => _loading = false);
          },
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8)),
          child: _loading
            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Color(0xFF2A1206), strokeWidth: 2))
            : Text(widget.price, style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600)))),
      ])),
    ]));
}

class _BundleCard extends StatefulWidget {
  final String icon, name, price, description, productId;
  final Future<void> Function(String) onBuy;
  const _BundleCard({required this.icon, required this.name, required this.price,
    required this.description, required this.productId, required this.onBuy});
  @override
  State<_BundleCard> createState() => _BundleCardState();
}

class _BundleCardState extends State<_BundleCard> {
  bool _loading = false;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: PSColors.bgCard, borderRadius: BorderRadius.circular(14),
      border: Border.all(color: PSColors.borderSubtle)),
    child: Row(children: [
      Text(widget.icon, style: const TextStyle(fontSize: 28)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.name, style: GoogleFonts.playfairDisplay(fontSize: 15, color: PSColors.textPrimary)),
        const SizedBox(height: 4),
        Text(widget.description, style: GoogleFonts.dmSans(fontSize: 12, color: PSColors.textSecondary, height: 1.5)),
        const SizedBox(height: 8),
        SizedBox(width: 120, child: ElevatedButton(
          onPressed: _loading ? null : () async {
            setState(() => _loading = true);
            await widget.onBuy(widget.productId);
            if (mounted) setState(() => _loading = false);
          },
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8)),
          child: _loading
            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Color(0xFF2A1206), strokeWidth: 2))
            : Text(widget.price, style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600)))),
      ])),
    ]));
}

class _RoomCard extends StatefulWidget {
  final String icon, name, price, description;
  final List<String> features;
  final bool unlocked, current;
  final String? productId;
  final Future<void> Function(String) onBuy;
  const _RoomCard({required this.icon, required this.name, required this.price,
    required this.description, required this.features, required this.unlocked,
    required this.current, required this.productId, required this.onBuy});
  @override
  State<_RoomCard> createState() => _RoomCardState();
}

class _RoomCardState extends State<_RoomCard> {
  bool _loading = false;
  @override
  Widget build(BuildContext context) {
    final borderColor = widget.current ? PSColors.ember : widget.unlocked ? const Color(0xFF80CBC4) : PSColors.borderSubtle;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: PSColors.bgCard, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: widget.current ? 1.5 : 1)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(widget.icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(child: Text(widget.name, style: GoogleFonts.playfairDisplay(fontSize: 18, color: PSColors.textPrimary))),
          if (widget.current)
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: PSColors.ember.withOpacity(0.15), borderRadius: BorderRadius.circular(12),
                border: Border.all(color: PSColors.ember.withOpacity(0.4))),
              child: Text('Your room', style: GoogleFonts.dmSans(fontSize: 11, color: PSColors.ember, fontWeight: FontWeight.w600)))
          else if (widget.unlocked)
            const Icon(Icons.check_circle_rounded, color: Color(0xFF80CBC4), size: 20),
        ]),
        const SizedBox(height: 8),
        Text(widget.description, style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textSecondary, height: 1.5)),
        const SizedBox(height: 12),
        ...widget.features.map((f) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(children: [
            Icon(Icons.check_rounded, size: 14, color: widget.unlocked ? PSColors.ember : PSColors.textMuted),
            const SizedBox(width: 6),
            Text(f, style: GoogleFonts.dmSans(fontSize: 13, color: widget.unlocked ? PSColors.textPrimary : PSColors.textMuted)),
          ]))),
        if (!widget.unlocked && widget.productId != null) ...[
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: _loading ? null : () async {
              setState(() => _loading = true);
              await widget.onBuy(widget.productId!);
              if (mounted) setState(() => _loading = false);
            },
            child: _loading
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Color(0xFF2A1206), strokeWidth: 2))
              : Text('Unlock for ${widget.price}', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600)))),
        ],
      ]));
  }
}
