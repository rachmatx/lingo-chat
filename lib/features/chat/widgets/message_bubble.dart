import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:intl/intl.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../../data/models/message_model.dart';
import '../../correction/widgets/correction_card.dart';
import '../../practice/controllers/practice_controller.dart';

/// Bubble chat untuk satu pesan (user atau AI)
class MessageBubble extends ConsumerStatefulWidget {
  final MessageModel message;

  const MessageBubble({super.key, required this.message});

  @override
  ConsumerState<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends ConsumerState<MessageBubble> {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isPlaying = false;
  double _speechRate = 0.5;

  bool get _isUser => widget.message.role == MessageRole.user;

  Future<void> _speak() async {
    if (_isPlaying) {
      await _flutterTts.stop();
      if (mounted) setState(() => _isPlaying = false);
      return;
    }
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(_speechRate);
    if (mounted) setState(() => _isPlaying = true);
    
    _flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => _isPlaying = false);
    });
    
    await _flutterTts.speak(widget.message.content);
  }

  void _saveWord() {
    // Show dialog to save word
    showDialog(
      context: context,
      builder: (ctx) {
        final ctrl = TextEditingController();
        return AlertDialog(
          title: const Text('Simpan Kosakata Baru'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(
              hintText: 'Masukkan kata atau frasa',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final word = ctrl.text.trim();
                if (word.isNotEmpty) {
                  await ref.read(flashcardsProvider.notifier).addWord(
                        word,
                        contextStr: widget.message.content,
                      );
                  if (mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Kosakata disimpan!')),
                    );
                  }
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        crossAxisAlignment:
            _isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Bubble
          Row(
            mainAxisAlignment:
                _isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!_isUser) ...[
                const AiAvatarCircle(),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.78,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: _isUser
                        ? colorScheme.primary
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(24),
                      topRight: const Radius.circular(24),
                      bottomLeft: Radius.circular(_isUser ? 24 : 8),
                      bottomRight: Radius.circular(_isUser ? 8 : 24),
                    ),
                  ),
                  child: _isUser
                      ? SelectableText(
                          widget.message.content,
                          style: TextStyle(
                            color: colorScheme.onPrimary,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        )
                      : MarkdownBody(
                          data: widget.message.content,
                          styleSheet: MarkdownStyleSheet(
                            p: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 15,
                              height: 1.4,
                            ),
                            strong: TextStyle(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                            code: TextStyle(
                              backgroundColor:
                                  colorScheme.surface.withValues(alpha: 0.5),
                              fontFamily: 'monospace',
                              fontSize: 13,
                            ),
                          ),
                        ),
                ),
              ),
              if (_isUser) const SizedBox(width: 8),
            ],
          ),

          // Actions row (Timestamp + TTS + Save Word)
          Padding(
            padding: EdgeInsets.only(
              top: 6,
              left: _isUser ? 0 : 44,
              right: _isUser ? 8 : 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('HH:mm').format(widget.message.createdAt.toLocal()),
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (!_isUser) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _speak,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        _isPlaying ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
                        size: 14,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  PopupMenuButton<double>(
                    initialValue: _speechRate,
                    tooltip: 'Kecepatan Suara',
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Text(
                        '${_speechRate}x',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    onSelected: (val) {
                      setState(() => _speechRate = val);
                      if (_isPlaying) _speak(); // restart with new speed
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 1.0, child: Text('1.0x Normal')),
                      PopupMenuItem(value: 0.75, child: Text('0.75x Lambat')),
                      PopupMenuItem(value: 0.5, child: Text('0.5x Sangat Lambat')),
                    ],
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: _saveWord,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.bookmark_add_outlined,
                        size: 14,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Correction card (hanya untuk pesan AI)
          if (!_isUser && widget.message.correction != null)
            Padding(
              padding: const EdgeInsets.only(left: 44, top: 4),
              child: CorrectionCard(correction: widget.message.correction!),
            ),
        ],
      ),
    );
  }
}

/// Avatar lingkaran untuk AI
class AiAvatarCircle extends StatelessWidget {
  const AiAvatarCircle({super.key});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      child: Text(
        '🤖',
        style: const TextStyle(fontSize: 14),
      ),
    );
  }
}

/// Widget loading indicator saat AI sedang mengetik
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _animation = Tween(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: colorScheme.primaryContainer,
            child: const Text('🤖', style: TextStyle(fontSize: 14)),
          ),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: AnimatedBuilder(
              animation: _animation,
              builder: (_, child) => Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (i) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Opacity(
                      opacity: (i == 0
                              ? _animation.value
                              : i == 1
                                  ? (1 - _animation.value) * 0.7 + 0.3
                                  : _animation.value * 0.5 + 0.3)
                          .clamp(0.3, 1.0),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
