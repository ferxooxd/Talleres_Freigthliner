import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/message_model.dart';
import '../../../providers/chat_provider.dart';
import 'audio_message_player.dart';
import 'message_status_icon.dart';
import 'package:provider/provider.dart';

class ChatMessageBubble extends StatefulWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.debugOnBuild,
    this.currentUserId,
  });

  final MessageModel message;
  final bool isMe;
  final int? currentUserId;

  @visibleForTesting
  final VoidCallback? debugOnBuild;

  @override
  State<ChatMessageBubble> createState() => _ChatMessageBubbleState();
}

class _ChatMessageBubbleState extends State<ChatMessageBubble> {
  bool _isEditing = false;
  final TextEditingController _editController = TextEditingController();

  @override
  void dispose() {
    _editController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    widget.debugOnBuild?.call();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bubbleColor = widget.isMe
        ? (isDark
              ? AppTheme.green.withValues(alpha: 0.18)
              : const Color(0xFFE8F8EF))
        : AppTheme.cardColor(context);
    final borderColor = widget.isMe
        ? (isDark
              ? AppTheme.green.withValues(alpha: 0.34)
              : const Color(0xFFCBEED8))
        : AppTheme.borderColor(context);
    final textColor = AppTheme.textColor(context);
    final timeColor = AppTheme.textMutedColor(context);

    return GestureDetector(
      onLongPress: widget.isMe && !_isEditing ? _showMessageMenu : null,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          widget.isMe ? 56 : 8,
          3,
          widget.isMe ? 8 : 56,
          3,
        ),
        child: Row(
          mainAxisAlignment: widget.isMe
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 10, 6),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: BorderRadius.circular(14).copyWith(
                    bottomRight: widget.isMe ? const Radius.circular(5) : null,
                    bottomLeft: !widget.isMe ? const Radius.circular(5) : null,
                  ),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (_isEditing)
                      _buildEditField(context)
                    else if (widget.message.isAudio) ...[
                      AudioMessagePlayer(
                        audioUrl: widget.message.audioUrl!,
                        isMe: widget.isMe,
                      ),
                      if (widget.message.content.isNotEmpty &&
                          widget.message.content != '🎤 Mensaje de voz') ...[
                        const SizedBox(height: 6),
                        Text(
                          widget.message.content,
                          textAlign: TextAlign.start,
                          softWrap: true,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 15,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ] else
                      Text(
                        widget.message.content,
                        textAlign: TextAlign.start,
                        softWrap: true,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          height: 1.25,
                        ),
                      ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatTime(widget.message.timestamp),
                          style: TextStyle(
                            color: timeColor,
                            fontSize: 11,
                            height: 1,
                          ),
                        ),
                        if (widget.isMe) ...[
                          const SizedBox(width: 4),
                          MessageStatusIcon(
                            status: widget.message.status,
                            size: 14,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditField(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _editController,
          maxLength: 2000,
          maxLines: null,
          style: TextStyle(
            color: AppTheme.textColor(context),
            fontSize: 15,
          ),
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: AppTheme.inputColor(context),
            counterText: '',
          ),
          onSubmitted: (_) => _submitEdit(),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () {
                setState(() {
                  _isEditing = false;
                  _editController.clear();
                });
              },
              child: Text(
                'Cancelar',
                style: TextStyle(
                  color: AppTheme.textMutedColor(context),
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _submitEdit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.green,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: Size.zero,
              ),
              child: const Text('Guardar', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ],
    );
  }

  void _submitEdit() async {
    final newContent = _editController.text.trim();
    if (newContent.isEmpty) return;

    final provider = context.read<ChatProvider>();
    final success = await provider.editMessage(widget.message.id, newContent);

    if (success && mounted) {
      setState(() {
        _isEditing = false;
        _editController.clear();
      });
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo editar el mensaje'),
          backgroundColor: AppTheme.red,
        ),
      );
    }
  }

  void _showMessageMenu() {
    final isTextMessage = !widget.message.isAudio;
    final isWithinTimeLimit = _isWithinEditTimeLimit();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isTextMessage && isWithinTimeLimit)
              ListTile(
                leading: Icon(Icons.edit, color: AppTheme.textColor(context)),
                title: Text(
                  'Editar mensaje',
                  style: TextStyle(color: AppTheme.textColor(context)),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _isEditing = true;
                    _editController.text = widget.message.content;
                  });
                },
              ),
            ListTile(
              leading: Icon(Icons.delete, color: AppTheme.red),
              title: Text(
                'Eliminar mensaje',
                style: TextStyle(color: AppTheme.red),
              ),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardColor(context),
        title: Text(
          'Eliminar mensaje',
          style: TextStyle(color: AppTheme.textColor(context)),
        ),
        content: Text(
          '¿Estás seguro de que quieres eliminar este mensaje?',
          style: TextStyle(color: AppTheme.textMutedColor(context)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancelar',
              style: TextStyle(color: AppTheme.textMutedColor(context)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final provider = context.read<ChatProvider>();
              final success = await provider.deleteMessage(widget.message.id);
              if (!success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('No se pudo eliminar el mensaje'),
                    backgroundColor: AppTheme.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  bool _isWithinEditTimeLimit() {
    if (widget.message.timestamp == null) return false;
    try {
      final messageTime = DateTime.parse(widget.message.timestamp!);
      final now = DateTime.now();
      final difference = now.difference(messageTime);
      return difference.inMinutes < 5;
    } catch (e) {
      return false;
    }
  }

  String _formatTime(String? rawTimestamp) {
    if (rawTimestamp == null || rawTimestamp.isEmpty) return '';

    final parsed = DateTime.tryParse(rawTimestamp);
    if (parsed == null) return '';

    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(parsed.hour)}:${twoDigits(parsed.minute)}';
  }
}
