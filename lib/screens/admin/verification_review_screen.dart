import 'package:flutter/material.dart';
import '../../theme/theme.dart';
import '../../services/verification_service.dart';

/// Admin-only screen to review pending photo verifications. Access is gated by
/// the `isAdmin` flag on the current user's Firestore doc (set it manually on
/// your own account). Approving sets the user's verified badge.
class VerificationReviewScreen extends StatefulWidget {
  const VerificationReviewScreen({super.key});

  @override
  State<VerificationReviewScreen> createState() => _VerificationReviewScreenState();
}

class _VerificationReviewScreenState extends State<VerificationReviewScreen> {
  bool _loading = true;
  bool _authorized = false;
  List<PendingVerification> _pending = [];
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final admin = await PSVerificationService.isCurrentUserAdmin();
    if (!admin) {
      if (!mounted) return;
      setState(() {
        _authorized = false;
        _loading = false;
      });
      return;
    }
    final pending = await PSVerificationService.pendingVerifications();
    if (!mounted) return;
    setState(() {
      _authorized = true;
      _pending = pending;
      _loading = false;
    });
  }

  Future<void> _decide(PendingVerification v, bool approve) async {
    setState(() => _busy.add(v.uid));
    try {
      if (approve) {
        await PSVerificationService.approve(v.uid);
      } else {
        await PSVerificationService.reject(v.uid);
      }
      if (!mounted) return;
      setState(() {
        _pending = _pending.where((p) => p.uid != v.uid).toList();
        _busy.remove(v.uid);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(approve ? 'Approved — badge granted.' : 'Rejected.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy.remove(v.uid));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.background,
      appBar: AppBar(
        backgroundColor: PSColors.background,
        elevation: 0,
        title: Text('Review verifications', style: TextStyle(color: PSColors.cream, fontFamily: 'Playfair Display')),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: PSColors.cream),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: PSColors.ember))
          : !_authorized
              ? Center(
                  child: Text('Not authorized.', style: TextStyle(color: PSColors.textMuted)),
                )
              : _pending.isEmpty
                  ? Center(
                      child: Text('No pending verifications.', style: TextStyle(color: PSColors.textMuted)),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _pending.length,
                      itemBuilder: (_, i) => _reviewCard(_pending[i]),
                    ),
    );
  }

  Widget _reviewCard(PendingVerification v) {
    final busy = _busy.contains(v.uid);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PSColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PSColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gesture asked: ${v.gesture}', style: TextStyle(color: PSColors.textMuted, fontSize: 13)),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _labeledImage('Selfie', v.selfieUrl)),
              const SizedBox(width: 12),
              Expanded(child: _labeledImage('Profile', v.profilePhotos.isNotEmpty ? v.profilePhotos.first : '')),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: busy ? null : () => _decide(v, false),
                  child: const Text('Reject'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: busy ? null : () => _decide(v, true),
                  child: busy
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Approve'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _labeledImage(String label, String url) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: PSColors.textMuted, fontSize: 12)),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: AspectRatio(
            aspectRatio: 1,
            child: url.isEmpty
                ? Container(
                    color: PSColors.bgInput,
                    child: Icon(Icons.image_not_supported_outlined, color: PSColors.textMuted),
                  )
                : Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: PSColors.bgInput,
                      child: Icon(Icons.broken_image_outlined, color: PSColors.textMuted),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
