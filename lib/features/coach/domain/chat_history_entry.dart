class ChatHistoryEntry {
  const ChatHistoryEntry({
    required this.title,
    required this.createdAt,
    this.messages = const [],
  });

  final String title;
  final DateTime createdAt;
  final List<ChatHistoryMessage> messages;

  Map<String, dynamic> toJson() => {
    'title': title,
    'createdAt': createdAt.toIso8601String(),
    'messages': messages.map((message) => message.toJson()).toList(),
  };

  static ChatHistoryEntry? fromJson(Map<String, dynamic> json) {
    final title = json['title'] as String?;
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    if (title == null || title.trim().isEmpty || createdAt == null) return null;
    final messages = (json['messages'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ChatHistoryMessage.fromJson)
        .whereType<ChatHistoryMessage>()
        .toList();
    return ChatHistoryEntry(
      title: title,
      createdAt: createdAt,
      messages: messages,
    );
  }
}

class ChatHistoryMessage {
  const ChatHistoryMessage({required this.text, required this.isUser});
  final String text;
  final bool isUser;
  Map<String, dynamic> toJson() => {'text': text, 'isUser': isUser};
  static ChatHistoryMessage? fromJson(Map<String, dynamic> json) {
    final text = json['text'];
    final isUser = json['isUser'];
    if (text is! String || isUser is! bool) return null;
    return ChatHistoryMessage(text: text, isUser: isUser);
  }
}
