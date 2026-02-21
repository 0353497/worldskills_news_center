import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class SkillsHighlightNewsDialog extends StatefulWidget {
  const SkillsHighlightNewsDialog({
    super.key,
    required this.publishTime,
    required this.content,
  });

  final String publishTime;
  final String content;

  @override
  State<SkillsHighlightNewsDialog> createState() =>
      _SkillsHighlightNewsDialogState();
}

class _SkillsHighlightNewsDialogState extends State<SkillsHighlightNewsDialog> {
  double fontsize = 12;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isAudioReady = false;

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.publishTime),
                IconButton(
                  onPressed: () => Navigator.pop,
                  icon: Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Flexible(
              child: Text(widget.content, style: TextStyle(fontSize: fontsize)),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () async {
                    await _playClickSound();
                    setState(() {
                      fontsize--;
                    });
                  },
                  icon: const Icon(Icons.minimize),
                ),
                IconButton(
                  onPressed: () async {
                    await _playClickSound();
                    setState(() {
                      fontsize++;
                    });
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _initAudio() async {
    try {
      await _audioPlayer.setAsset(
        "assets/media-files/sound_effect/zoom_button.wav",
      );
      _isAudioReady = true;
    } catch (_) {
      _isAudioReady = false;
    }
  }

  Future<void> _playClickSound() async {
    if (!_isAudioReady) {
      return;
    }

    try {
      await _audioPlayer.seek(Duration.zero);
      await _audioPlayer.play();
    } catch (_) {}
  }
}
