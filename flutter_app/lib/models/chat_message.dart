class ChatMessageModel {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isAudio;
  final List<String>? receipts;

  ChatMessageModel({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isAudio = false,
    this.receipts,
  });

  factory ChatMessageModel.fromUser(String text, {bool isAudio = false}) {
    return ChatMessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
      isAudio: isAudio,
    );
  }

  factory ChatMessageModel.fromAi(String text, {List<String>? receipts}) {
    return ChatMessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: false,
      timestamp: DateTime.now(),
      receipts: receipts,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'is_user': isUser,
      'created_at': timestamp.toIso8601String(),
      'is_audio': isAudio,
      if (receipts != null && receipts!.isNotEmpty) 'receipts': receipts,
    };
  }

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      text: json['text']?.toString() ?? '',
      isUser: json['is_user'] == true,
      timestamp: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      isAudio: json['is_audio'] == true,
      receipts: json['receipts'] != null ? List<String>.from(json['receipts']) : null,
    );
  }
}
