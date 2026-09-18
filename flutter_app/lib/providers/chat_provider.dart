import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../models/chat_message.dart';
import '../models/chat_session.dart';
import '../services/local_storage_service.dart';
import '../services/direct_ai_service.dart';
import 'data_provider.dart';

class ChatProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient();
  final LocalStorageService _storage = LocalStorageService();
  final DirectAiService _directAi = DirectAiService();

  List<ChatSession> _sessions = [];
  String? _currentSessionId;
  bool _isSending = false;

  List<ChatSession> get sessions => _sessions;
  String? get currentSessionId => _currentSessionId;
  bool get isSending => _isSending;

  ChatSession get currentSession {
    if (_sessions.isEmpty) {
      final initial = ChatSession.create();
      _sessions.add(initial);
      _currentSessionId = initial.id;
      return initial;
    }
    final found = _sessions.firstWhere(
      (s) => s.id == _currentSessionId,
      orElse: () => _sessions.first,
    );
    _currentSessionId = found.id;
    return found;
  }

  List<ChatMessageModel> get messages => currentSession.messages;

  Future<void> loadHistory() async {
    try {
      final data = await _storage.loadData();
      final rawSessions = (data['chat_sessions'] ?? []) as List;

      if (rawSessions.isNotEmpty) {
        _sessions = rawSessions
            .map((s) => ChatSession.fromJson(s as Map<String, dynamic>))
            .toList();
      } else {
        // Migration from legacy flat chat list if present
        final legacyChat = (data['chat'] ?? []) as List;
        final initial = ChatSession.create(title: 'المحادثة الأولى');
        if (legacyChat.isNotEmpty) {
          initial.messages.clear();
          for (final item in legacyChat) {
            final text = item['text']?.toString() ?? '';
            if (text.isNotEmpty) {
              initial.messages.add(ChatMessageModel(
                id: item['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
                text: text,
                isUser: item['is_user'] == true,
                timestamp: DateTime.tryParse(item['created_at']?.toString() ?? '') ?? DateTime.now(),
              ));
            }
          }
        }
        _sessions = [initial];
      }

      if (_sessions.isEmpty) {
        _sessions.add(ChatSession.create());
      }

      _currentSessionId = _sessions.first.id;
      notifyListeners();
    } catch (_) {
      if (_sessions.isEmpty) {
        _sessions.add(ChatSession.create());
        _currentSessionId = _sessions.first.id;
      }
      notifyListeners();
    }
  }

  void createNewSession() {
    final newSession = ChatSession.create();
    _sessions.insert(0, newSession);
    _currentSessionId = newSession.id;
    notifyListeners();
    _persistChatHistory();
  }

  void selectSession(String sessionId) {
    if (_sessions.any((s) => s.id == sessionId)) {
      _currentSessionId = sessionId;
      notifyListeners();
    }
  }

  void deleteSession(String sessionId) {
    _sessions.removeWhere((s) => s.id == sessionId);
    if (_sessions.isEmpty) {
      final fresh = ChatSession.create();
      _sessions.add(fresh);
      _currentSessionId = fresh.id;
    } else if (_currentSessionId == sessionId) {
      _currentSessionId = _sessions.first.id;
    }
    notifyListeners();
    _persistChatHistory();
  }

  void renameSession(String sessionId, String newTitle) {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx != -1 && newTitle.trim().isNotEmpty) {
      _sessions[idx].title = newTitle.trim();
      notifyListeners();
      _persistChatHistory();
    }
  }

  Future<void> sendMessage(String text, {
    DataProvider? dataProvider,
    String scope = 'all',
    bool fast = false,
  }) async {
    final query = text.trim();
    if (query.isEmpty) return;

    final session = currentSession;
    final userMsg = ChatMessageModel.fromUser(query);
    session.messages.add(userMsg);
    session.updatedAt = DateTime.now();

    // Automatically name session if it's new
    if (session.title == 'محادثة جديدة' || session.title == 'المحادثة الأولى') {
      session.title = query.length > 25 ? '${query.substring(0, 25)}…' : query;
    }

    _isSending = true;
    notifyListeners();

    // 1. Direct AI Agent processing with user context and actions execution
    try {
      await _directAi.init();
      if (_directAi.isConfigured) {
        final userContext = dataProvider?.buildFullAiContext() ?? '';
        final chatHistory = session.messages
            .where((m) => m.text.isNotEmpty)
            .map((m) => {
                  'role': m.isUser ? 'user' : 'assistant',
                  'content': m.text,
                })
            .toList();

        final result = await _directAi.chatWithActions(
          messages: chatHistory,
          userContext: userContext,
        );

        if (result != null) {
          final reply = result['reply']?.toString() ?? 'تمام، تم استيعاب كلامك ✨';
          List<String>? receipts;

          // Execute extracted actions in DataProvider if available
          if (dataProvider != null) {
            final execRes = await dataProvider.executeAgentActions(result, defaultText: query);
            final r = execRes['receipts'] as List?;
            if (r != null && r.isNotEmpty) {
              receipts = r.map((e) => e.toString()).toList();
            }
          }

          session.messages.add(ChatMessageModel.fromAi(reply, receipts: receipts));
          session.updatedAt = DateTime.now();
          _isSending = false;
          notifyListeners();
          await _persistChatHistory();
          return;
        }
      }
    } catch (e) {
      debugPrint('Direct AI chatWithActions error: $e');
    }

    // 2. Fallback to API endpoint if available
    try {
      final payload = session.messages
          .where((m) => m.text.isNotEmpty)
          .map((m) => {
                'role': m.isUser ? 'user' : 'assistant',
                'content': m.text,
              })
          .toList();

      final res = await _api.post('/api/ask', body: {
        'messages': payload,
        'scope': scope,
        'fast': fast,
      });

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final reply = data['reply']?.toString() ?? '';
        if (reply.isNotEmpty) {
          session.messages.add(ChatMessageModel.fromAi(reply));
          session.updatedAt = DateTime.now();
          _isSending = false;
          notifyListeners();
          await _persistChatHistory();
          return;
        }
      }
    } catch (apiErr) {
      debugPrint('Chat API fallback error: $apiErr');
    }

    // 3. Smart local offline fallback
    await Future.delayed(const Duration(milliseconds: 400));
    final fallback = _generateLocalAiReply(query, dataProvider);
    session.messages.add(ChatMessageModel.fromAi(fallback));
    session.updatedAt = DateTime.now();
    _isSending = false;
    notifyListeners();

    await _persistChatHistory();
  }

  Future<void> clearCurrentSession() async {
    final session = currentSession;
    session.messages.clear();
    session.messages.add(ChatMessageModel.fromAi(
      'تم مسح هذه المحادثة بنجاح. كيف يمكنني مساعدتك الآن؟ ✨',
    ));
    notifyListeners();
    await _persistChatHistory();
  }

  Future<void> _persistChatHistory() async {
    try {
      final data = await _storage.loadData();
      data['chat_sessions'] = _sessions.map((s) => s.toJson()).toList();
      data['chat'] = currentSession.messages.map((m) => m.toJson()).toList();
      await _storage.saveData(data);
    } catch (_) {}
  }

  String _generateLocalAiReply(String query, DataProvider? dataProvider) {
    final q = query.toLowerCase();
    final name = dataProvider?.userName ?? 'صديقي';

    if (q.contains('مرحبا') || q.contains('أهلا') || q.contains('سلام') || q.contains('مساء') || q.contains('صباح')) {
      return 'أهلاً وسهلاً يا $name! كيف يمكنني مساعدتك في تنظيم يومك ومتابعة إنجازاتك اليوم؟ 😊';
    }

    if (q.contains('اسم') || q.contains('اسمي')) {
      return 'أهلاً بك يا $name! أنا متذكر اسمك وكل بياناتك المسجلة في دوّنلي 🌟';
    }

    if (q.contains('عادة') || q.contains('عادات') || q.contains('التزام') || q.contains('روتين')) {
      return 'العادات تبنى بالاستمرارية اليومية وليس بالجهد المضاعف المؤقت! حاول البدء بخطوات بسيطة (أقل من 5 دقائق يومياً) وثبّت وقتها في جدولك، وسجل تقدمك يومياً في تبويب **العادات** 🌿';
    }

    if (q.contains('مهمة') || q.contains('مهام') || q.contains('تسويف') || q.contains('تنظيم') || q.contains('شغل')) {
      return 'لتنظيم مهامك بكفاءة:\n1. حدد **3 مهام رئيسية فقط** تركز عليها اليوم.\n2. قسّم المهام الكبيرة إلى خطوات صغيرة سهلة البدء.\n3. استخدم مؤقت للعمل 25 دقيقة متواصلة دون مقاطعات.\n\nتستطيع إضافة مهامك ومتابعتها مباشرة من تبويب **المهام** ✅';
    }

    if (q.contains('فلوس') || q.contains('مصاريف') || q.contains('ميزانية') || q.contains('صرف') || q.contains('دخل')) {
      return 'أهم قاعدة مالية هي **«ادخر قبل أن تنفق»**! سجل كل نفقة مهما كانت بسيطة فور حدوثها في تبويب **المالية** لتتعرف على وجهة أموالك وتتحكم في ميزانيتك الشهرية بدقة 🪙';
    }

    if (q.contains('صحة') || q.contains('تعب') || q.contains('نوم') || q.contains('مزاج') || q.contains('رياضة')) {
      return 'صحتك وراحتك النفسية هي محرك كل إنتاجية! احرص على:\n- شرب كوب ماء كل ساعة.\n- المشي وتغيير وضعية الجلوس.\n- النوم من 7 إلى 8 ساعات يومياً.\n\nيمكنك تسجيل حالتك ومزاجك اليومي في تبويب **الصحة** 🩺';
    }

    if (q.contains('شكرا') || q.contains('تسلم') || q.contains('يعطيك')) {
      return 'العفو، دائماً في خدمتك يا $name! أنا هنا لمساعدتك في أي وقت لتحقيق أفضل ما لديك ✨';
    }

    return 'سؤال ممتاز! لتطبيق ذلك في يومك، دوّن أفكارك وخطواتك القادمة أولاً بأول. تذكر أن التغيير الحقيقي يبدأ بالتدوين المنتظم والمراجعة اليومية. هل ترغب في إضافة مهمة أو فكرة جديدة في دفترك الآن؟ 💡';
  }
}
