import 'chat_message.dart';

class ChatSession {
  final String id;
  String title;
  final DateTime createdAt;
  DateTime updatedAt;
  final List<ChatMessageModel> messages;

  ChatSession({
    required this.id,
    required this.title,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ChatMessageModel>? messages,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        messages = messages ?? [];

  factory ChatSession.create({String? title}) {
    final now = DateTime.now();
    return ChatSession(
      id: 'session_${now.millisecondsSinceEpoch}',
      title: title ?? 'محادثة جديدة',
      createdAt: now,
      updatedAt: now,
      messages: [
        ChatMessageModel.fromAi(
          'أهلاً بك! أنا دوّنلي، مساعدك الشخصي الذكي. كيف يمكنني مساعدتك في تنظيم يومك ومتابعة تفاصيلك اليوم؟ ✨',
        ),
      ],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'messages': messages.map((m) => m.toJson()).toList(),
    };
  }

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    final rawMessages = (json['messages'] ?? []) as List;
    return ChatSession(
      id: json['id']?.toString() ?? 'session_${DateTime.now().millisecondsSinceEpoch}',
      title: json['title']?.toString() ?? 'محادثة',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
      messages: rawMessages.map((m) => ChatMessageModel.fromJson(m as Map<String, dynamic>)).toList(),
    );
  }
}
