import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = [
    ChatMessage(
      id: '1',
      text: 'Analyze an attachment',
      sender: MessageSender.user,
      timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
    ChatMessage(
      id: '2',
      text:
          "That's a fantastic idea! As an AI, I can't directly \"see\" an image you attach.\n\n"
          "But don't worry, you can still get your analysis! Just **describe your meal to me in as much detail as possible.** Tell me:\n\n"
          "* **What foods were on the plate?** (e.g., chicken breast, pasta, broccoli)\n"
          "* **Roughly how much of each?** (e.g., \"a palm-sized piece of chicken,\" \"a cup of pasta,\" \"half a plate of broccoli\")\n"
          "* **How was it cooked?** (e.g., grilled, fried, steamed, with oil/butter)\n"
          "* **Any sauces or dressings?**\n\n"
          "I'm ready when you are! Let's break it down together.",
      sender: MessageSender.ai,
      timestamp: DateTime.now().subtract(const Duration(minutes: 9)),
    ),
    ChatMessage(
      id: '3',
      text: 'I ate grilled chicken breast with brown rice for lunch',
      sender: MessageSender.user,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    ChatMessage(
      id: '4',
      text: 'I ate grilled chicken breast with brown rice for lunch',
      sender: MessageSender.user,
      timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
    ),
    ChatMessage(
      id: '5',
      text: 'kkk',
      sender: MessageSender.user,
      timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
    ),
  ];

  List<ChatMessage> get messages => List.unmodifiable(_messages);

  void sendMessage(String text, {String? imagePath}) {
    if (text.trim().isEmpty && imagePath == null) return;
    _messages.add(
      ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: text,
        sender: MessageSender.user,
        timestamp: DateTime.now(),
        imageAttachmentPath: imagePath,
      ),
    );
    notifyListeners();

    // Auto AI reply
    Future.delayed(const Duration(milliseconds: 600), () {
      _messages.add(
        ChatMessage(
          id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
          text:
              "Great! I logged that for you. That adds approximately **450 kcal** with **38g protein**, **45g carbs**, and **8g fats**.",
          sender: MessageSender.ai,
          timestamp: DateTime.now(),
        ),
      );
      notifyListeners();
    });
  }

  void clearHistory() {
    _messages.clear();
    notifyListeners();
  }
}
