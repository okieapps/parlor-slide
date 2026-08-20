import 'dart:io';
import 'package:flutter/material.dart';
import '../../theme/theme.dart';
import '../../services/profile_service.dart';
import '../../services/verification_service.dart';

class PhotoVerificationScreen extends StatefulWidget {
  final VoidCallback onComplete;
  final VoidCallback onSkip;

  const PhotoVerificationScreen({
    super.key,
    required this.onComplete,
    required this.onSkip,
  });

  @override
  State<PhotoVerificationScreen> createState() => _PhotoVerificationScreenState();
}

class _PhotoVerificationScreenState extends State<PhotoVerificationScreen> {
  late final String _gesture;
  File? _selfie;
  bool _submitting = false;
  bool _submitted = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _gesture = PSVerificationService.randomGesture();
  }

  Future<void> _takeSelfie() async {
    try {
      final file = await PSProfileService.pickImage(fromCamera: true);
      if (file == null) return;
      if (!mounted) return;
      setState(() {
        _selfie = file;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not open the camera.');
    }
  }

  Future<void> _submit() async {
    if (_selfie == null) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await PSVerificationService.submitSelfie(_selfie!, _gesture);
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitted = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = 'Upload failed. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.bgSurface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (!_submitted)
            TextButton(
              onPressed: widget.onSkip,
              child: const Text('Skip for now', style: TextStyle(color: PSColors.textMuted)),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: _submitted ? _successView() : _captureView(),
        ),
      ),
    );
  }

  Widget _captureView() {
    return Column(
      children: [
        const Spacer(),
        const Text('📸', style: TextStyle(fontSize: 72)),
        const SizedBox(height: 24),
        const Text(
          'Verify your photos',
          style: TextStyle(fontFamily: 'Playfair Display', fontSize: 28, fontWeight: FontWeight.w700, color: PSColors.textPrimary),
        ),
        const SizedBox(height: 16),
        const Text(
          'Take a quick selfie so we can confirm you match your photos. It keeps Parlor Slide real for everyone.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: PSColors.textMuted, height: 1.5),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: PSColors.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: PSColors.ember.withOpacity(0.4)),
          ),
          child: Column(
            children: [
              const Text('In your selfie, please:', style: TextStyle(color: PSColors.textMuted, fontSize: 13)),
              const SizedBox(height: 6),
              Text(
                _gesture,
                textAlign: TextAlign.center,
                style: const TextStyle(color: PSColors.ember, fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (_selfie != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(_selfie!, height: 150, fit: BoxFit.cover),
          ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: PSColors.error, fontSize: 13)),
        ],
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: OutlinedButton.icon(
            onPressed: _submitting ? null : _takeSelfie,
            icon: const Icon(Icons.camera_alt_outlined),
            label: Text(_selfie == null ? 'Take selfie' : 'Retake'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: (_selfie == null || _submitting) ? null : _submit,
            child: _submitting
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Submit for verification', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _successView() {
    return Column(
      children: [
        const Spacer(),
        const Text('✅', style: TextStyle(fontSize: 72)),
        const SizedBox(height: 24),
        const Text(
          'Submitted!',
          style: TextStyle(fontFamily: 'Playfair Display', fontSize: 28, fontWeight: FontWeight.w700, color: PSColors.textPrimary),
        ),
        const SizedBox(height: 16),
        const Text(
          "We'll review your selfie and add your verified badge once it's approved. You can keep using Parlor Slide in the meantime.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: PSColors.textMuted, height: 1.5),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: widget.onComplete,
            child: const Text('Done', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
