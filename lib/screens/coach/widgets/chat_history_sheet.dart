import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../features/coach/data/chat_history_repository.dart';
import '../../../features/coach/domain/chat_history_entry.dart';

class ChatHistorySheet extends StatefulWidget {
  final VoidCallback? onNewChat;
  final VoidCallback? onClearAll;
  final ValueChanged<ChatHistoryEntry>? onOpen;
  final bool canClear;
  final ValueChanged<ChatHistoryEntry>? onDelete;

  const ChatHistorySheet({
    super.key,
    this.onNewChat,
    this.onClearAll,
    this.onOpen,
    this.canClear = true,
    this.onDelete,
  });

  static Future<void> show(
    BuildContext context, {
    VoidCallback? onNewChat,
    VoidCallback? onClearAll,
    ValueChanged<ChatHistoryEntry>? onOpen,
    bool canClear = true,
    ValueChanged<ChatHistoryEntry>? onDelete,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          Colors.transparent, // Transparent outside rounded corners
      builder: (_) => ChatHistorySheet(
        onNewChat: onNewChat,
        onClearAll: onClearAll,
        onOpen: onOpen,
        canClear: canClear,
        onDelete: onDelete,
      ),
    );
  }

  @override
  State<ChatHistorySheet> createState() => _ChatHistorySheetState();
}

class _ChatHistorySheetState extends State<ChatHistorySheet> {
  final ChatHistoryRepository _repository = ChatHistoryRepository();
  List<ChatHistoryEntry>? _historySessions;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final sessions = await _repository.load();
    if (mounted) setState(() => _historySessions = sessions);
  }

  Future<void> _clear() async {
    await _repository.clear();
    widget.onClearAll?.call();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final historySessions = _historySessions;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.outlineWarm,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Chat History',
                  style: AppTypography.titleMedium.copyWith(
                    color: colors.textPrimary,
                    fontSize: 18,
                  ),
                ),
              ),
              TextButton(
                onPressed: widget.canClear ? _clear : null,
                child: Text(
                  'Clear all',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.accentRed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (historySessions == null)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (historySessions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No conversations yet',
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            )
          else
            ...historySessions.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: colors.surfaceAlt,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: AppIcon(
                      'ic_chat_outline',
                      color: colors.textSecondary,
                      size: 20,
                    ),
                    title: Text(
                      item.title,
                      style: AppTypography.bodyMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      _formatTime(item.createdAt),
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: 'Delete conversation',
                      icon: Icon(
                        Icons.delete_outline,
                        color: colors.textSecondary,
                      ),
                      onPressed: widget.canClear
                          ? () async {
                              await _repository.deleteConversation(
                                item.createdAt,
                              );
                              widget.onDelete?.call(item);
                              await _load();
                            }
                          : null,
                    ),
                    onTap: () {
                      widget.onOpen?.call(item);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              );
            }),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                widget.onNewChat?.call();
                Navigator.of(context).pop();
              },
              icon: const AppIcon('ic_plus', color: Colors.white, size: 20),
              label: Text(
                'New Chat',
                style: AppTypography.sectionHeader.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentGreen,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime value) {
    final now = DateTime.now();
    final isToday =
        value.year == now.year &&
        value.month == now.month &&
        value.day == now.day;
    final time =
        '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
    return isToday
        ? 'Today, $time'
        : '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}, $time';
  }
}
