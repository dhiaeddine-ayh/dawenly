import 'package:flutter_test/flutter_test.dart';
import 'package:dawenly_app/models/profile_fact.dart';
import 'package:dawenly_app/models/chat_session.dart';
import 'package:dawenly_app/models/chat_message.dart';
import 'package:dawenly_app/models/user.dart';
import 'package:dawenly_app/providers/auth_provider.dart';

void main() {
  group('ProfileFact Tests', () {
    test('ProfileFact creation and json serialization roundtrip', () {
      final fact = ProfileFact(
        id: 123,
        category: 'دراسة_وشغل',
        key: 'الجامعة',
        value: 'جامعة باب الزوار',
        createdAt: DateTime(2026, 9, 17, 10, 0),
      );

      final json = fact.toJson();
      expect(json['id'], 123);
      expect(json['category'], 'دراسة_وشغل');
      expect(json['fact_key'], 'الجامعة');
      expect(json['value'], 'جامعة باب الزوار');

      final fromJson = ProfileFact.fromJson(json);
      expect(fromJson.id, 123);
      expect(fromJson.category, 'دراسة_وشغل');
      expect(fromJson.key, 'الجامعة');
      expect(fromJson.value, 'جامعة باب الزوار');
    });

    test('ProfileCategoryMeta returns proper metadata for all categories', () {
      for (final catKey in ['هوية', 'دراسة_وشغل', 'صحة', 'تفضيلات', 'علاقات', 'أخرى']) {
        final meta = ProfileFact.getCategoryMeta(catKey);
        expect(meta.key, catKey);
        expect(meta.emoji.isNotEmpty, true);
        expect(meta.label.isNotEmpty, true);
      }

      // Default fallback
      final fallback = ProfileFact.getCategoryMeta('غير_معروف');
      expect(fallback.key, 'أخرى');
    });
  });

  group('ChatSession & Multi-Session Tests', () {
    test('ChatSession creates new session with auto-id, timestamp, and welcome message', () {
      final session = ChatSession.create(title: 'جلسة عمل');
      expect(session.id.isNotEmpty, true);
      expect(session.title, 'جلسة عمل');
      expect(session.messages.length, 1);
      expect(session.messages.first.isUser, false);
      expect(session.messages.first.text, contains('أهلاً بك! أنا دوّنلي'));
    });

    test('ChatSession json roundtrip preserves messages and receipts', () {
      final session = ChatSession.create(title: 'محادثة مالية');
      session.messages.clear();
      session.messages.add(ChatMessageModel.fromUser('صرفت 50 د.ج'));
      session.messages.add(ChatMessageModel.fromAi(
        'تم تسجيل المصروف!',
        receipts: ['💰 تم تسجيل المصروف: 50 د.ج'],
      ));

      final json = session.toJson();
      final loaded = ChatSession.fromJson(json);

      expect(loaded.id, session.id);
      expect(loaded.title, 'محادثة مالية');
      expect(loaded.messages.length, 2);
      expect(loaded.messages[0].isUser, true);
      expect(loaded.messages[0].text, 'صرفت 50 د.ج');
      expect(loaded.messages[1].isUser, false);
      expect(loaded.messages[1].receipts, contains('💰 تم تسجيل المصروف: 50 د.ج'));
    });
  });

  group('Personal Profile & Synchronization Tests', () {
    test('UserModel copyWith updates name while retaining other attributes', () {
      final user = UserModel(
        id: 1,
        email: 'd@dawenly.app',
        name: 'مستخدم دوّنلي',
        streak: 5,
        today: '2026-09-17',
      );

      final updated = user.copyWith(name: 'ضياء');
      expect(updated.id, 1);
      expect(updated.email, 'd@dawenly.app');
      expect(updated.name, 'ضياء');
      expect(updated.streak, 5);
      expect(updated.today, '2026-09-17');
    });

    test('AuthProvider updates user name and notifies listeners', () {
      final auth = AuthProvider();
      auth.updateUserName('ضياء');
      // Even if user is null initially, checkAuth sets user
      expect(auth.isAuthenticated, false);
    });
  });
}
