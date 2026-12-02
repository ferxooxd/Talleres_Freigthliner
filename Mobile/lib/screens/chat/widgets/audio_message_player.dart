import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../../core/theme/app_theme.dart';

class AudioMessagePlayer extends StatefulWidget {
  const AudioMessagePlayer({
    super.key,
    required this.audioUrl,
    required this.isMe,
  });

  final String audioUrl;
  final bool isMe;

  @override
  State<AudioMessagePlayer> createState() => _AudioMessagePlayerState();
}

class _AudioMessagePlayerState extends State<AudioMessagePlayer> {
  final AudioPlayer _player = AudioPlayer();
  bool _isLoading = false;
  bool _hasError = false;
  String? _loadedSource;

  bool get _isRemote => widget.audioUrl.startsWith('http');

  @override
  void initState() {
    super.initState();
    _player.playerStateStream.listen((state) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_isLoading) return;

    try {
      if (_player.playing) {
        await _player.pause();
        return;
      }

      // Recargar si el audio cambio (mensaje optimista local -> url remota)
      if (_loadedSource != widget.audioUrl) {
        setState(() {
          _isLoading = true;
          _hasError = false;
        });
        if (_isRemote) {
          await _player.setUrl(widget.audioUrl);
        } else {
          await _player.setFilePath(widget.audioUrl);
        }
        _loadedSource = widget.audioUrl;
      }

      await _player.play();
    } catch (e) {
      debugPrint('Error reproduciendo audio: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatDuration(Duration? d) {
    if (d == null) return '0:00';
    final minutes = d.inMinutes;
    final seconds = d.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = widget.isMe ? AppTheme.green : AppTheme.textColor(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: _hasError ? null : _togglePlay,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: _isLoading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: iconColor,
                    ),
                  )
                : Icon(
                    _player.playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: iconColor,
                    size: 22,
                  ),
          ),
        ),
        const SizedBox(width: 8),
        StreamBuilder<Duration?>(
          stream: _player.positionStream,
          builder: (context, snapshot) {
            return StreamBuilder<Duration?>(
              stream: _player.durationStream,
              builder: (context, durationSnapshot) {
                final position = snapshot.data ?? Duration.zero;
                final duration =
                    durationSnapshot.data ?? _player.duration ?? Duration.zero;
                return Text(
                  '${_formatDuration(position)} / ${_formatDuration(duration)}',
                  style: TextStyle(
                    color: AppTheme.textMutedColor(context),
                    fontSize: 12,
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
