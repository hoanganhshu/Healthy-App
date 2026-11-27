import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../features/coach/data/coach_repository.dart';
import '../../features/coach/data/chat_history_repository.dart';
import '../../features/coach/domain/chat_history_entry.dart';
import '../../features/coach/domain/coach_context.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/profile/presentation/profile_cubit.dart';
import 'widgets/chat_history_sheet.dart';

typedef CoachScreen = ChatScreen;

class ChatScreen extends StatefulWidget {
  final bool showBackButton;
  final String? initialPrompt;
  final ui.Image? preloadedChicken;
  final ui.Image? preloadedYogurt;

  const ChatScreen({
    super.key,
    this.showBackButton = false,
    this.initialPrompt,
    this.preloadedChicken,
    this.preloadedYogurt,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final CoachRepository _coach = CoachRepository();
  final ChatHistoryRepository _history = ChatHistoryRepository();
  final List<_ChatMessage> _messages = [];
  bool _sending = false;
  DateTime? _conversationCreatedAt;

  @override
  void initState() {
    super.initState();
    if (widget.initialPrompt != null && widget.initialPrompt!.isNotEmpty) {
      _textController.text = widget.initialPrompt!;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final question = _textController.text.trim();
    if (question.isEmpty || _sending) {
      return;
    }
    setState(() {
      _messages.add(_ChatMessage(question, true));
      _sending = true;
      _textController.clear();
    });
    // History is supplementary: an unavailable local store must not prevent
    // the actual Coach request from being sent.
    _conversationCreatedAt ??= DateTime.now();
    final now = DateTime.now();
    final dateKey =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final home = context.read<HomeCubit>().state;
    final coachContext = CoachContext(
      profile: context.read<ProfileCubit>().state,
      date: now,
      log: home.isLoaded ? home.logs[dateKey] : null,
      journalAvailable: home.isLoaded,
    );
    await _saveConversation();
    try {
      final reply = await _coach.reply(
        question,
        context: coachContext.describe(),
        history: _messages
            .take(_messages.length - 1)
            .map((m) => ChatHistoryMessage(text: m.text, isUser: m.isUser))
            .toList(),
      );
      if (mounted) {
        setState(() => _messages.add(_ChatMessage(reply, false)));
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _messages.add(
            const _ChatMessage(
              'I could not reach AI Coach right now. Check your connection and AI configuration, then try again.',
              false,
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        await _saveConversation();
      }
    }
  }

  Future<void> _saveConversation() async {
    if (_messages.isEmpty || _conversationCreatedAt == null) return;
    try {
      final title = _messages.first.text;
      await _history.saveConversation(
        ChatHistoryEntry(
          title: title.length > 80 ? '${title.substring(0, 77)}...' : title,
          createdAt: _conversationCreatedAt!,
          messages: _messages
              .map((m) => ChatHistoryMessage(text: m.text, isUser: m.isUser))
              .toList(),
        ),
      );
    } catch (_) {}
  }

  void _startNewChat() {
    if (_sending) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Wait for the current reply before starting a new chat.',
          ),
        ),
      );
      return;
    }
    setState(() {
      _messages.clear();
      _conversationCreatedAt = null;
      _textController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final name = context.watch<ProfileCubit>().state.name.trim();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final screenBg = isDark ? const Color(0xFF141715) : const Color(0xFFF9F9F9);
    final cardBg = isDark ? const Color(0xFF1E2220) : Colors.white;
    final bubbleAiBg = isDark
        ? const Color(0xFF262A28)
        : const Color(0xFFEEEEEE);
    final outlineColor = isDark
        ? const Color(0xFF2E3330)
        : const Color(0xFFCFC4C5).withValues(alpha: 0.5);

    return Scaffold(
      backgroundColor: screenBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A1D1B) : Colors.white,
                border: Border(
                  bottom: BorderSide(color: outlineColor, width: 1),
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.maybePop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.centerLeft,
                      child: Icon(
                        Icons.arrow_back,
                        size: 22,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF2E3330)
                                    : const Color(0xFFE8E8E8),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: outlineColor,
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.auto_awesome,
                                size: 16,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'AI Coach',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF22C55E),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Online',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: 11,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => ChatHistorySheet.show(
                      context,
                      onNewChat: _startNewChat,
                      canClear: !_sending,
                      onDelete: (entry) {
                        if (entry.createdAt != _conversationCreatedAt ||
                            !mounted) {
                          return;
                        }
                        setState(() {
                          _messages.clear();
                          _conversationCreatedAt = null;
                          _textController.clear();
                        });
                      },
                      onClearAll: () {
                        if (!mounted) return;
                        setState(() {
                          _messages.clear();
                          _conversationCreatedAt = null;
                          _textController.clear();
                        });
                      },
                      onOpen: (entry) {
                        if (_sending) return;
                        setState(() {
                          _conversationCreatedAt = entry.createdAt;
                          _messages
                            ..clear()
                            ..addAll(
                              entry.messages.isEmpty
                                  ? [_ChatMessage(entry.title, true)]
                                  : entry.messages.map(
                                      (m) => _ChatMessage(m.text, m.isUser),
                                    ),
                            );
                        });
                      },
                    ),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.centerRight,
                      child: Icon(
                        Icons.more_vert,
                        size: 22,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Chat Messages Canvas
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // MESSAGE 1: AI Coach
                    _buildAiMessage(
                      text:
                          'Hi${name.isEmpty ? '' : ', $name'}. What would you like help with today?',
                      time: '9:41 AM',
                      bubbleBg: bubbleAiBg,
                      colors: colors,
                      outlineColor: outlineColor,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 18),

                    ..._messages.expand(
                      (message) => [
                        message.isUser
                            ? _buildUserMessage(message.text, colors, isDark)
                            : _buildAiMessage(
                                text: message.text,
                                time: 'Now',
                                bubbleBg: bubbleAiBg,
                                colors: colors,
                                outlineColor: outlineColor,
                                isDark: isDark,
                              ),
                        const SizedBox(height: 18),
                      ],
                    ),

                    // Suggested Prompts Chips Row
                    Padding(
                      padding: const EdgeInsets.only(left: 36),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildPromptChip(
                              'Review my day',
                              colors,
                              outlineColor,
                              cardBg,
                            ),
                            const SizedBox(width: 8),
                            _buildPromptChip(
                              'Plan next meal',
                              colors,
                              outlineColor,
                              cardBg,
                            ),
                            const SizedBox(width: 8),
                            _buildPromptChip(
                              'Analyze food',
                              colors,
                              outlineColor,
                              cardBg,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Typing Indicator
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAiAvatar(colors, outlineColor, isDark),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: bubbleAiBg,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(4),
                              topRight: Radius.circular(18),
                              bottomLeft: Radius.circular(18),
                              bottomRight: Radius.circular(18),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildDot(colors),
                              const SizedBox(width: 4),
                              _buildDot(colors),
                              const SizedBox(width: 4),
                              _buildDot(colors),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Input Bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                border: Border(top: BorderSide(color: outlineColor, width: 1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: outlineColor, width: 1),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.add,
                            size: 22,
                            color: colors.textPrimary,
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _textController,
                            onSubmitted: (_) => _send(),
                            textInputAction: TextInputAction.send,
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 14,
                              color: colors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Ask your nutrition coach...',
                              hintStyle: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: 14,
                                color: colors.textSecondary.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _sending ? null : _send,
                          icon: _sending
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  Icons.send,
                                  size: 22,
                                  color: colors.textSecondary,
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Home Indicator Line
                  Container(
                    width: 120,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.textPrimary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAiAvatar(dynamic colors, Color outlineColor, bool isDark) {
    return Container(
      width: 28,
      height: 28,
      margin: const EdgeInsets.only(top: 2),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2E3330) : const Color(0xFFE8E8E8),
        shape: BoxShape.circle,
        border: Border.all(color: outlineColor, width: 1),
      ),
      child: Center(
        child: Icon(Icons.auto_awesome, size: 15, color: colors.textPrimary),
      ),
    );
  }

  Widget _buildAiMessage({
    required String text,
    required String time,
    required Color bubbleBg,
    required dynamic colors,
    required Color outlineColor,
    required bool isDark,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAiAvatar(colors, outlineColor, isDark),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: bubbleBg,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 15,
                    color: colors.textPrimary,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                time,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 10,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUserMessage(String text, dynamic colors, bool isDark) => Align(
    alignment: Alignment.centerRight,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 290),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.textPrimary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppTypography.fontFamily,
          fontSize: 15,
          color: isDark ? const Color(0xFF141715) : Colors.white,
        ),
      ),
    ),
  );

  Widget _buildPromptChip(
    String label,
    dynamic colors,
    Color outlineColor,
    Color cardBg,
  ) {
    return GestureDetector(
      onTap: () {
        _textController.text = label;
        _send();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: outlineColor, width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: colors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildDot(dynamic colors) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: colors.textSecondary,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage(this.text, this.isUser);
  final String text;
  final bool isUser;
}
