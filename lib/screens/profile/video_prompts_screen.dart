import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../services/video_prompt_service.dart';
import '../../widgets/video_prompt_player.dart';

class VideoPromptsScreen extends StatefulWidget {
  const VideoPromptsScreen({super.key});

  @override
  State<VideoPromptsScreen> createState() => _VideoPromptsScreenState();
}

class _VideoPromptsScreenState extends State<VideoPromptsScreen> {
  bool _loading = true;
  List<VideoPrompt> _prompts = [];
  int? _busyIndex;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prompts = await PSVideoPromptService.load();
    if (!mounted) return;
    setState(() {
      _prompts = prompts;
      _loading = false;
    });
  }

  VideoPrompt _slot(int i) => i < _prompts.length ? _prompts[i] : const VideoPrompt(prompt: '', videoUrl: '');

  Future<void> _recordFor(int index) async {
    final prompt = await _choosePrompt();
    if (prompt == null) return;
    File? video;
    try {
      video = await PSVideoPromptService.recordVideo();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open the camera.')));
      return;
    }
    if (video == null) return;
    setState(() => _busyIndex = index);
    try {
      final updated = await PSVideoPromptService.save(index: index, prompt: prompt, video: video);
      if (!mounted) return;
      setState(() {
        _prompts = updated;
        _busyIndex = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _busyIndex = null);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Upload failed. Try again.')));
    }
  }

  Future<String?> _choosePrompt() async {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: PSColors.bgElevated,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 36,
              height: 4,
              decoration: BoxDecoration(color: PSColors.borderDefault, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Choose a prompt', style: TextStyle(color: PSColors.textMuted)),
            ),
            ...PSVideoPromptService.promptOptions.map(
              (p) => ListTile(
                title: Text(p, style: GoogleFonts.dmSans(color: PSColors.textPrimary)),
                onTap: () => Navigator.pop(context, p),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _play(String url) {
    showModalBottomSheet(context: context, backgroundColor: Colors.black, isScrollControlled: true, builder: (_) => SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: VideoPromptPlayer(url: url))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.background,
      appBar: AppBar(
        backgroundColor: PSColors.background,
        elevation: 0,
        title: Text('Video prompts', style: TextStyle(color: PSColors.cream, fontFamily: 'Playfair Display')),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: PSColors.cream),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: PSColors.ember))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Record up to ${PSVideoPromptService.maxPrompts} short clips (max 30s) so matches can hear your voice and see your vibe.',
                  style: GoogleFonts.dmSans(color: PSColors.textMuted, height: 1.5),
                ),
                const SizedBox(height: 20),
                for (int i = 0; i < PSVideoPromptService.maxPrompts; i++) _slotCard(i),
              ],
            ),
    );
  }

  Widget _slotCard(int i) {
    final slot = _slot(i);
    final busy = _busyIndex == i;
    final hasVideo = !slot.isEmpty;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PSColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: hasVideo ? PSColors.ember.withOpacity(0.4) : PSColors.borderSubtle),
      ),
      child: Row(
        children: [
          Icon(
            hasVideo ? Icons.check_circle_rounded : Icons.videocam_outlined,
            color: hasVideo ? PSColors.ember : PSColors.textMuted,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasVideo ? slot.prompt : 'Empty slot',
                  style: TextStyle(color: hasVideo ? PSColors.textPrimary : PSColors.textMuted, fontWeight: FontWeight.w600),
                ),
                if (hasVideo)
                  Text('Recorded', style: GoogleFonts.dmSans(color: PSColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          if (hasVideo && !busy) IconButton(icon: const Icon(Icons.play_circle_outline, color: PSColors.ember), onPressed: () => _play(slot.videoUrl)),
          busy
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
              : TextButton(
                  onPressed: () => _recordFor(i),
                  child: Text(hasVideo ? 'Redo' : 'Record', style: TextStyle(color: PSColors.copper)),
                ),
        ],
      ),
    );
  }
}
