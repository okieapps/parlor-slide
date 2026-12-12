import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../theme/theme.dart';

/// Plays a video prompt from a network URL. Tap to play/pause; loops.
class VideoPromptPlayer extends StatefulWidget {
  final String url;
  const VideoPromptPlayer({super.key, required this.url});

  @override
  State<VideoPromptPlayer> createState() => _VideoPromptPlayerState();
}

class _VideoPromptPlayerState extends State<VideoPromptPlayer> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
      await c.initialize();
      await c.setLooping(true);
      if (!mounted) {
        c.dispose();
        return;
      }
      setState(() {
        _controller = c;
        _ready = true;
      });
      c.play();
    } catch (e) {
      if (mounted) setState(() => _error = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error) {
      return const AspectRatio(
        aspectRatio: 9 / 16,
        child: Center(child: Text('Could not play this video.', style: TextStyle(color: PSColors.textMuted))),
      );
    }
    final c = _controller;
    if (!_ready || c == null) {
      return const AspectRatio(
        aspectRatio: 9 / 16,
        child: Center(child: CircularProgressIndicator(color: PSColors.ember)),
      );
    }
    return GestureDetector(
      onTap: () => setState(() => c.value.isPlaying ? c.pause() : c.play()),
      child: AspectRatio(
        aspectRatio: c.value.aspectRatio == 0 ? 9 / 16 : c.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(c),
            if (!c.value.isPlaying)
              Container(
                decoration: const BoxDecoration(color: Colors.black26, shape: BoxShape.circle),
                padding: const EdgeInsets.all(12),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 44),
              ),
          ],
        ),
      ),
    );
  }
}
